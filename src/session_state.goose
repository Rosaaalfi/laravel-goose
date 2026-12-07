import json;
import .session_id;

// shortcut: values stay raw JSON until typed decoding and flash aging are ported.
let MAX_SESSION_KEY_BYTES = 256;
let MAX_SESSION_PATH_SEGMENTS = 32;
let MAX_SESSION_PAYLOAD_BYTES = 1048576;

struct Session {
    id:      u8[40],
    payload: u8[>..],
}

fn valid_utf8_continuation(c: u8) -> bool {
    return c >= 0x80 && c <= 0xBF;
}

fn valid_utf8(text: u8[:]) -> bool {
    var i = 0;
    while i < text.len {
        let c = text[i];
        if c <= 0x7F { i++; continue; }

        var length = 0;
        var min_second: u8 = 0x80;
        var max_second: u8 = 0xBF;
        if c >= 0xC2 && c <= 0xDF { length = 2; }
        else if c == 0xE0 { length = 3; min_second = 0xA0; }
        else if c >= 0xE1 && c <= 0xEC { length = 3; }
        else if c == 0xED { length = 3; max_second = 0x9F; }
        else if c >= 0xEE && c <= 0xEF { length = 3; }
        else if c == 0xF0 { length = 4; min_second = 0x90; }
        else if c >= 0xF1 && c <= 0xF3 { length = 4; }
        else if c == 0xF4 { length = 4; max_second = 0x8F; }
        else { return false; }

        if i + length > text.len { return false; }
        if text[i + 1] < min_second || text[i + 1] > max_second { return false; }
        if length >= 3 && !valid_utf8_continuation(text[i + 2]) { return false; }
        if length == 4 && !valid_utf8_continuation(text[i + 3]) { return false; }
        i += length;
    }
    return true;
}

fn valid_session_key(key: u8[:]) -> bool {
    if key.len == 0 || key.len > MAX_SESSION_KEY_BYTES { return false; }
    for c in key {
        if !((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') ||
             (c >= '0' && c <= '9') || c == '_' || c == '-' || c == '.') {
            return false;
        }
    }
    return true;
}

fn validate_session_payload(payload: u8[:]) -> u8[] {
    if payload.len > MAX_SESSION_PAYLOAD_BYTES { return "session payload exceeds 1 MiB"; }
    if !valid_utf8(payload) { return "session payload is not valid UTF-8"; }
    var reader = json::reader(payload);
    if json::peek(reader) != '{' { return "session payload must be a JSON object"; }
    json::skip(reader);
    if !json::finish(reader) { return json::message(reader); }
    return "";
}

fn new_session_state(id: u8[:], payload: u8[:]) -> Session, u8[] {
    var session = Session { id: [0; 40], payload: [] };
    if !valid_session_id(id) { return session, "invalid session id"; }
    let payload_error = validate_session_payload(payload);
    if payload_error.len > 0 { return session, payload_error; }

    for c, i in id { session.id[i] = c; }
    session.payload.append(payload);
    return session, "";
}

fn session_state_id(session: Session&) -> u8[:] {
    return session.id;
}

fn session_state_payload(session: Session&) -> u8[:] {
    return session.payload;
}

fn session_path_segment_count(path: u8[:]) -> i64 {
    var count = 1;
    for c in path { if c == '.' { count++; } }
    return count;
}

fn session_path_segment(path: u8[:], wanted: i64) -> u8[:], bool {
    var start = 0;
    var index = 0;
    for c, i in path {
        if c != '.' { continue; }
        if index == wanted { return path[start..i], true; }
        index++;
        start = i + 1;
    }
    if index == wanted { return path[start..], true; }
    return "", false;
}

fn session_array_index(segment: u8[:]) -> i64, bool {
    if segment.len == 0 { return 0, false; }
    var index: i64 = 0;
    for c in segment {
        if c < '0' || c > '9' { return 0, false; }
        let digit = (c - '0') as! i64;
        if index > (MAX_SESSION_PAYLOAD_BYTES - digit) / 10 { return 0, false; }
        index = index * 10 + digit;
    }
    return index, true;
}

recursive fn find_session_json_path(text: u8[:], base: i64, path: u8[:], depth: i64,
                                    segment_count: i64, scratch: u8[>..]&) -> i64, i64, bool {
    let segment, segment_found = session_path_segment(path, depth);
    if !segment_found { return 0, 0, false; }
    var reader = json::reader(text);
    let container = json::peek(reader);
    if container == '{' {
        reader.pos++;
        if json::peek(reader) == '}' { return 0, 0, false; }
        var found = false;
        var matched_start: i64 = 0;
        var matched_end:   i64 = 0;
        loop {
            if json::peek(reader) != '"' { return 0, 0, false; }
            let key = json::read_string(reader, scratch);
            if reader.error.len > 0 || json::peek(reader) != ':' { return 0, 0, false; }
            reader.pos++;
            if json::peek(reader) == 0 { return 0, 0, false; }
            let value_start = reader.pos;
            json::skip(reader);
            if reader.error.len > 0 { return 0, 0, false; }
            let value_end = reader.pos;

            if key == segment {
                if depth + 1 == segment_count {
                    found = true;
                    matched_start = base + value_start;
                    matched_end = base + value_end;
                } else {
                    let start, end, child_found = find_session_json_path(
                        text[value_start..value_end], base + value_start, path, depth + 1,
                        segment_count, scratch,
                    );
                    found = child_found;
                    if child_found { matched_start = start; matched_end = end; }
                }
            }

            let separator = json::peek(reader);
            if separator == '}' {
                reader.pos++;
                break;
            }
            if separator != ',' { return 0, 0, false; }
            reader.pos++;
        }
        if !json::finish(reader) { return 0, 0, false; }
        return matched_start, matched_end, found;
    }
    if container == '[' {
        let wanted, index_found = session_array_index(segment);
        if !index_found { return 0, 0, false; }
        reader.pos++;
        var index: i64 = 0;
        if json::peek(reader) == ']' { return 0, 0, false; }
        loop {
            if json::peek(reader) == 0 { return 0, 0, false; }
            let value_start = reader.pos;
            json::skip(reader);
            if reader.error.len > 0 { return 0, 0, false; }
            let value_end = reader.pos;
            if index == wanted {
                if depth + 1 == segment_count {
                    return base + value_start, base + value_end, true;
                }
                return find_session_json_path(
                    text[value_start..value_end], base + value_start, path, depth + 1,
                    segment_count, scratch,
                );
            }
            index++;
            let separator = json::peek(reader);
            if separator == ']' { break; }
            if separator != ',' { return 0, 0, false; }
            reader.pos++;
        }
    }
    return 0, 0, false;
}

fn session_get_json(session: Session&, path: u8[:]) -> u8[], bool, u8[] {
    var value: u8[>..] = [];
    if !valid_session_key(path) { return value, false, "invalid session path"; }
    let segment_count = session_path_segment_count(path);
    if segment_count > MAX_SESSION_PATH_SEGMENTS { return value, false, "session path is too deep"; }
    let payload_error = validate_session_payload(session.payload);
    if payload_error.len > 0 { return value, false, payload_error; }

    var scratch: u8[>..] = [];
    let start, end, found = find_session_json_path(session.payload, 0, path, 0, segment_count, scratch);
    if found { value.append(session.payload[start..end]); }
    return value, found, "";
}

fn rewrite_session_payload(payload: u8[:], key: u8[:], value_json: u8[:], remove: bool) -> u8[], bool, u8[] {
    var output: u8[>..] = [];
    if !valid_session_key(key) { return output, false, "invalid session key"; }
    let payload_error = validate_session_payload(payload);
    if payload_error.len > 0 { return output, false, payload_error; }

    if !remove {
        if value_json.len > MAX_SESSION_PAYLOAD_BYTES { return output, false, "session value exceeds 1 MiB"; }
        if !valid_utf8(value_json) { return output, false, "session value is not valid UTF-8"; }
        var value_reader = json::reader(value_json);
        json::skip(value_reader);
        if !json::finish(value_reader) { return output, false, json::message(value_reader); }
    }

    var reader = json::reader(payload);
    var scratch: u8[>..] = [];
    var found = false;
    var has_member = false;
    output.push('{');
    if json::peek(reader) != '{' { return [], false, "session payload must be a JSON object"; }
    reader.pos++;
    if json::peek(reader) != '}' {
        loop {
            if json::peek(reader) != '"' { return [], false, "invalid session payload key"; }
            let key_start = reader.pos;
            let parsed_key = json::read_string(reader, scratch);
            let key_end = reader.pos;
            if reader.error.len > 0 { return [], false, json::message(reader); }
            if json::peek(reader) != ':' { return [], false, "invalid session payload object"; }
            reader.pos++;
            if json::peek(reader) == 0 { return [], false, "invalid session payload value"; }
            let value_start = reader.pos;
            json::skip(reader);
            if reader.error.len > 0 { return [], false, json::message(reader); }
            let value_end = reader.pos;

            if parsed_key == key {
                found = true;
            } else {
                if has_member { output.push(','); }
                output.append(reader.text[key_start..key_end]);
                output.push(':');
                output.append(reader.text[value_start..value_end]);
                has_member = true;
            }

            let separator = json::peek(reader);
            if separator == '}' {
                reader.pos++;
                break;
            }
            if separator != ',' { return [], false, "invalid session payload separator"; }
            reader.pos++;
        }
    } else {
        reader.pos++;
    }
    if !json::finish(reader) { return [], false, json::message(reader); }

    if !remove {
        if has_member { output.push(','); }
        json::format_string(output, key);
        output.push(':');
        output.append(value_json);
    }
    output.push('}');
    if output.len > MAX_SESSION_PAYLOAD_BYTES { return [], found, "session payload exceeds 1 MiB"; }
    return output, found, "";
}

recursive fn append_session_path_json(output: u8[>..]&, path: u8[:], depth: i64,
                                     segment_count: i64, value_json: u8[:]) {
    let segment, found = session_path_segment(path, depth);
    if !found { return; }
    json::format_key(output, segment);
    if depth + 1 == segment_count {
        output.append(value_json);
        return;
    }
    output.push('{');
    append_session_path_json(output, path, depth + 1, segment_count, value_json);
    output.push('}');
}

recursive fn rewrite_session_json_path(text: u8[:], path: u8[:], depth: i64, segment_count: i64,
                                       value_json: u8[:], remove: bool, scratch: u8[>..]&,
                                       output: u8[>..]&) -> bool, i64 {
    let segment, segment_found = session_path_segment(path, depth);
    if !segment_found { output.append(text); return false, 0; }
    var reader = json::reader(text);
    let container = json::peek(reader);
    if container == '{' {
        reader.pos++;
        var found = false;
        var matched_start: i64 = 0;
        if json::peek(reader) == '}' {
            reader.pos++;
        } else {
            loop {
                if json::peek(reader) != '"' { return false, 1; }
                let key = json::read_string(reader, scratch);
                if reader.error.len > 0 || json::peek(reader) != ':' { return false, 1; }
                reader.pos++;
                if json::peek(reader) == 0 { return false, 1; }
                let value_start = reader.pos;
                json::skip(reader);
                if reader.error.len > 0 { return false, 1; }
                let value_end = reader.pos;
                if key == segment {
                    found = true;
                    matched_start = value_start;
                }
                let separator = json::peek(reader);
                if separator == '}' { reader.pos++; break; }
                if separator != ',' { return false, 1; }
                reader.pos++;
            }
        }
        if !json::finish(reader) { return false, 1; }
        if remove && depth + 1 == segment_count && !found {
            output.append(text);
            return false, 0;
        }

        scratch = [];
        reader = json::reader(text);
        json::peek(reader);
        reader.pos++;
        output.push('{');
        var has_member = false;
        if json::peek(reader) != '}' {
            loop {
                let key_start = reader.pos;
                let key = json::read_string(reader, scratch);
                let key_end = reader.pos;
                if reader.error.len > 0 || json::peek(reader) != ':' { return false, 1; }
                reader.pos++;
                if json::peek(reader) == 0 { return false, 1; }
                let value_start = reader.pos;
                json::skip(reader);
                if reader.error.len > 0 { return false, 1; }
                let value_end = reader.pos;
                let is_match = key == segment;

                if !(is_match && remove && depth + 1 == segment_count) {
                    if has_member { output.push(','); }
                    output.append(reader.text[key_start..key_end]);
                    output.push(':');
                    if is_match && value_start == matched_start && depth + 1 < segment_count {
                        scratch = [];
                        let child_changed, child_error = rewrite_session_json_path(
                            reader.text[value_start..value_end], path, depth + 1, segment_count,
                            value_json, remove, scratch, output,
                        );
                        if child_error != 0 { return false, child_error; }
                        if child_changed { found = true; }
                        else { found = false; }
                    } else if is_match && value_start == matched_start &&
                              depth + 1 == segment_count && !remove {
                        output.append(value_json);
                        found = true;
                    } else {
                        output.append(reader.text[value_start..value_end]);
                    }
                    has_member = true;
                } else {
                    found = true;
                }

                let separator = json::peek(reader);
                if separator == '}' { reader.pos++; break; }
                if separator != ',' { return false, 1; }
                reader.pos++;
            }
        } else {
            reader.pos++;
        }

        if !remove && !found {
            if has_member { output.push(','); }
            if depth + 1 == segment_count {
                json::format_key(output, segment);
                output.append(value_json);
            } else {
                append_session_path_json(output, path, depth, segment_count, value_json);
            }
            found = true;
        }
        output.push('}');
        if remove { return found, 0; }
        return found, 0;
    }

    if container == '[' {
        let wanted, index_found = session_array_index(segment);
        var scan = json::reader(text);
        json::peek(scan);
        scan.pos++;
        var index: i64 = 0;
        if json::peek(scan) != ']' {
            loop {
                if json::peek(scan) == 0 { return false, 1; }
                let value_start = scan.pos;
                json::skip(scan);
                if scan.error.len > 0 { return false, 1; }
                let value_end = scan.pos;
                index++;
                let separator = json::peek(scan);
                if separator == ']' { scan.pos++; break; }
                if separator != ',' { return false, 1; }
                scan.pos++;
            }
        } else {
            scan.pos++;
        }
        if !json::finish(scan) { return false, 1; }

        if !index_found || wanted > index {
            if remove { output.append(text); return false, 0; }
            output.push('{');
            json::format_key(output, segment);
            if depth + 1 == segment_count { output.append(value_json); }
            else {
                output.push('{');
                append_session_path_json(output, path, depth + 1, segment_count, value_json);
                output.push('}');
            }
            output.push('}');
            return true, 0;
        }
        if wanted == index {
            if remove { output.append(text); return false, 0; }
            scan = json::reader(text);
            json::peek(scan);
            scan.pos++;
            output.push('[');
            var has_item = false;
            if json::peek(scan) != ']' {
                loop {
                    let value_start = scan.pos;
                    json::skip(scan);
                    if scan.error.len > 0 { return false, 1; }
                    let value_end = scan.pos;
                    if has_item { output.push(','); }
                    output.append(scan.text[value_start..value_end]);
                    has_item = true;
                    let separator = json::peek(scan);
                    if separator == ']' { scan.pos++; break; }
                    scan.pos++;
                }
            } else {
                scan.pos++;
            }
            if has_item { output.push(','); }
            if depth + 1 == segment_count { output.append(value_json); }
            else {
                output.push('{');
                append_session_path_json(output, path, depth + 1, segment_count, value_json);
                output.push('}');
            }
            output.push(']');
            return true, 0;
        }

        scratch = [];
        scan = json::reader(text);
        json::peek(scan);
        scan.pos++;
        output.push('[');
        var item: i64 = 0;
        var has_item = false;
        var changed = false;
        loop {
            let value_start = scan.pos;
            json::skip(scan);
            if scan.error.len > 0 { return false, 1; }
            let value_end = scan.pos;
            if has_item { output.push(','); }
            if index_found && item == wanted {
                if depth + 1 == segment_count && remove {
                    output.append("null");
                    changed = true;
                } else if depth + 1 == segment_count {
                    output.append(value_json);
                    changed = true;
                } else {
                    scratch = [];
                    let child_changed, child_error = rewrite_session_json_path(
                        scan.text[value_start..value_end], path, depth + 1, segment_count,
                        value_json, remove, scratch, output,
                    );
                    if child_error != 0 { return false, child_error; }
                    changed = child_changed;
                }
            } else {
                output.append(scan.text[value_start..value_end]);
            }
            has_item = true;
            item++;
            let separator = json::peek(scan);
            if separator == ']' { scan.pos++; break; }
            if separator != ',' { return false, 1; }
            scan.pos++;
        }
        if !json::finish(scan) { return false, 1; }
        output.push(']');
        return changed, 0;
    }

    if remove { output.append(text); return false, 0; }
    output.push('{');
    append_session_path_json(output, path, depth, segment_count, value_json);
    output.push('}');
    return true, 0;
}

fn rewrite_session_path_payload(payload: u8[:], path: u8[:], value_json: u8[:], remove: bool) -> u8[], bool, u8[] {
    var output: u8[>..] = [];
    if !valid_session_key(path) { return output, false, "invalid session path"; }
    let segment_count = session_path_segment_count(path);
    if segment_count > MAX_SESSION_PATH_SEGMENTS { return output, false, "session path is too deep"; }
    let payload_error = validate_session_payload(payload);
    if payload_error.len > 0 { return output, false, payload_error; }
    if !remove {
        if value_json.len > MAX_SESSION_PAYLOAD_BYTES { return output, false, "session value exceeds 1 MiB"; }
        if !valid_utf8(value_json) { return output, false, "session value is not valid UTF-8"; }
        var value_reader = json::reader(value_json);
        json::skip(value_reader);
        if !json::finish(value_reader) { return output, false, json::message(value_reader); }
    }
    var scratch: u8[>..] = [];
    let changed, error = rewrite_session_json_path(
        payload, path, 0, segment_count, value_json, remove, scratch, output,
    );
    if error != 0 { return [], false, "invalid JSON during session path rewrite"; }
    if output.len > MAX_SESSION_PAYLOAD_BYTES {
        return [], changed, "session payload exceeds 1 MiB";
    }
    return output, changed, "";
}

fn rewrite_session_value(payload: u8[:], key: u8[:], value_json: u8[:], remove: bool) -> u8[], bool, u8[] {
    if session_path_segment_count(key) == 1 {
        return rewrite_session_payload(payload, key, value_json, remove);
    }
    return rewrite_session_path_payload(payload, key, value_json, remove);
}

fn session_put_json(session: Session&, key: u8[:], value_json: u8[:]) -> u8[] {
    let updated, _, err = rewrite_session_value(session.payload, key, value_json, false);
    if err.len > 0 { return err; }
    session.payload = copy(updated);
    return "";
}

fn session_forget(session: Session&, key: u8[:]) -> bool, u8[] {
    let updated, found, err = rewrite_session_value(session.payload, key, "", true);
    if err.len > 0 { return false, err; }
    if found { session.payload = copy(updated); }
    return found, "";
}

fn session_exists(session: Session&, key: u8[:]) -> bool, u8[] {
    let _, found, err = session_get_json(session, key);
    if err.len > 0 { return false, err; }
    return found, "";
}

fn session_has(session: Session&, key: u8[:]) -> bool, u8[] {
    let value, found, err = session_get_json(session, key);
    if err.len > 0 { return false, err; }
    return found && value != "null", "";
}
