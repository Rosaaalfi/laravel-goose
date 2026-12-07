import std;
import json;
import crypto from "../crypto";
import .session_id;
import .session_state;

let SESSION_ID = "0123456789abcdefghijklmnopqrstuvwxyzABCD";

fn main() {
    var session, start_error = new_session_state(
        SESSION_ID,
        "  {\"count\":3,\"count\":4,\"nested\":{\"items\":[true,null]},\"nullable\":null,\"escaped\":\"line\\nvalue\",\"\\u0074heme\":\"dark\",\"precise\":12.00}  ",
    );
    assert(start_error.len == 0);
    assert(session_state_id(session) == SESSION_ID);
    assert(session_state_payload(session).len > 0);

    let count_json, count_found, count_error = session_get_json(session, "count");
    assert(count_error.len == 0);
    assert(count_found);
    assert(count_json == "4");

    let nested_json, nested_found, nested_error = session_get_json(session, "nested");
    assert(nested_error.len == 0);
    assert(nested_found);
    assert(nested_json == "{\"items\":[true,null]}");

    let escaped_json, escaped_found, escaped_error = session_get_json(session, "escaped");
    assert(escaped_error.len == 0);
    assert(escaped_found);
    assert(escaped_json == "\"line\\nvalue\"");
    let theme_json, theme_found, theme_error = session_get_json(session, "theme");
    assert(theme_error.len == 0);
    assert(theme_found);
    assert(theme_json == "\"dark\"");

    let first_item, first_item_found, first_item_error = session_get_json(session, "nested.items.0");
    assert(first_item_error.len == 0);
    assert(first_item_found);
    assert(first_item == "true");
    let second_item, second_item_found, second_item_error = session_get_json(session, "nested.items.1");
    assert(second_item_error.len == 0);
    assert(second_item_found);
    assert(second_item == "null");
    let _, missing_item_found, missing_item_error = session_get_json(session, "nested.items.2");
    assert(missing_item_error.len == 0);
    assert(!missing_item_found);
    let _, invalid_descent_found, invalid_descent_error = session_get_json(session, "nullable.child");
    assert(invalid_descent_error.len == 0);
    assert(!invalid_descent_found);

    let profile_put_error = session_put_json(session, "nested.profile.name", "\"Taylor\"");
    assert(profile_put_error.len == 0);
    let profile_name, profile_name_found, profile_name_error = session_get_json(session, "nested.profile.name");
    assert(profile_name_error.len == 0);
    assert(profile_name_found);
    assert(profile_name == "\"Taylor\"");
    assert(session_put_json(session, "nested.items.2", "false").len == 0);
    assert(session_put_json(session, "nested.items.1.label", "\"kept\"").len == 0);
    let appended_item, appended_found, appended_error = session_get_json(session, "nested.items.2");
    assert(appended_error.len == 0);
    assert(appended_found);
    assert(appended_item == "false");
    let replaced_null, replaced_null_found, replaced_null_error =
        session_get_json(session, "nested.items.1.label");
    assert(replaced_null_error.len == 0);
    assert(replaced_null_found);
    assert(replaced_null == "\"kept\"");
    let removed_item, removed_item_error = session_forget(session, "nested.items.0");
    assert(removed_item_error.len == 0);
    assert(removed_item);
    let null_item, null_item_found, null_item_error = session_get_json(session, "nested.items.0");
    assert(null_item_error.len == 0);
    assert(null_item_found);
    assert(null_item == "null");
    let removed_name, removed_name_error = session_forget(session, "nested.profile.name");
    assert(removed_name_error.len == 0);
    assert(removed_name);
    let empty_profile, empty_profile_found, empty_profile_error = session_get_json(session, "nested.profile");
    assert(empty_profile_error.len == 0);
    assert(empty_profile_found);
    assert(empty_profile == "{}");
    let unchanged_number, unchanged_number_found, unchanged_number_error = session_get_json(session, "precise");
    assert(unchanged_number_error.len == 0);
    assert(unchanged_number_found);
    assert(unchanged_number == "12.00");
    let unchanged_escaped_key, unchanged_escaped_key_found, unchanged_escaped_key_error =
        session_get_json(session, "theme");
    assert(unchanged_escaped_key_error.len == 0);
    assert(unchanged_escaped_key_found);
    assert(unchanged_escaped_key == "\"dark\"");

    var duplicate_session, duplicate_error =
        new_session_state(SESSION_ID, "{\"outer\":{\"item\":1,\"item\":2}}");
    assert(duplicate_error.len == 0);
    assert(session_put_json(duplicate_session, "outer.item", "3").len == 0);
    let duplicate_value, duplicate_found, duplicate_read_error =
        session_get_json(duplicate_session, "outer.item");
    assert(duplicate_read_error.len == 0);
    assert(duplicate_found);
    assert(duplicate_value == "3");
    let duplicate_removed, duplicate_remove_error = session_forget(duplicate_session, "outer.item");
    assert(duplicate_remove_error.len == 0);
    assert(duplicate_removed);
    let _, duplicate_still_found, duplicate_missing_error =
        session_get_json(duplicate_session, "outer.item");
    assert(duplicate_missing_error.len == 0);
    assert(!duplicate_still_found);

    var gap_session, gap_error = new_session_state(SESSION_ID, "{\"values\":[1]}");
    assert(gap_error.len == 0);
    assert(session_put_json(gap_session, "values.3", "2").len == 0);
    let converted_array, converted_array_found, converted_array_error =
        session_get_json(gap_session, "values");
    assert(converted_array_error.len == 0);
    assert(converted_array_found);
    assert(converted_array == "{\"3\":2}");

    let exists, exists_error = session_exists(session, "nullable");
    assert(exists_error.len == 0);
    assert(exists);
    let nested_exists, nested_exists_error = session_exists(session, "nested.items.0");
    assert(nested_exists_error.len == 0);
    assert(nested_exists);
    let nested_has, nested_has_error = session_has(session, "nested.items.0");
    assert(nested_has_error.len == 0);
    assert(!nested_has);
    let has, has_error = session_has(session, "nullable");
    assert(has_error.len == 0);
    assert(!has);

    var encoded_string: u8[>..] = [];
    json::format_string(encoded_string, "saved");
    assert(session_put_json(session, "status", encoded_string).len == 0);
    let status_json, status_found, status_error = session_get_json(session, "status");
    assert(status_error.len == 0);
    assert(status_found);
    assert(status_json == "\"saved\"");

    let removed, remove_error = session_forget(session, "count");
    assert(remove_error.len == 0);
    assert(removed);
    let _, count_still_found, missing_error = session_get_json(session, "count");
    assert(missing_error.len == 0);
    assert(!count_still_found);

    var original: u8[>..] = [];
    original.append(session_state_payload(session));
    assert(session_put_json(session, "invalid", "{").len > 0);
    assert(session_state_payload(session) == original);
    assert(session_put_json(session, "nested.invalid", "{").len > 0);
    assert(session_state_payload(session) == original);
    var oversized_value: u8[>..] = [];
    oversized_value.push('"');
    for i in 1048577 { oversized_value.push('x'); }
    oversized_value.push('"');
    assert(session_put_json(session, "large", oversized_value).len > 0);
    assert(session_state_payload(session) == original);
    assert(session_put_json(session, "nested.large", oversized_value).len > 0);
    assert(session_state_payload(session) == original);
    assert(session_put_json(session, "invalid key", "true").len > 0);
    let _, invalid_key_error = session_forget(session, "invalid key");
    assert(invalid_key_error.len > 0);
    var near_limit_payload: u8[>..] = [];
    near_limit_payload.append("{\"pad\":\"");
    for i in 1048565 { near_limit_payload.push('x'); }
    near_limit_payload.append("\"}");
    var near_limit_session, near_limit_error = new_session_state(SESSION_ID, near_limit_payload);
    assert(near_limit_error.len == 0);
    var near_limit_original: u8[>..] = [];
    near_limit_original.append(session_state_payload(near_limit_session));
    assert(session_put_json(near_limit_session, "extra.path", "true").len > 0);
    assert(session_state_payload(near_limit_session) == near_limit_original);
    var deep_path: u8[>..] = [];
    for i in 33 {
        if i > 0 { deep_path.push('.'); }
        deep_path.push('a');
    }
    let _, deep_path_found, deep_path_error = session_get_json(session, deep_path);
    assert(!deep_path_found);
    assert(deep_path_error.len > 0);
    assert(session_put_json(session, deep_path, "true").len > 0);

    let _, invalid_id_error = new_session_state("bad", "{}");
    assert(invalid_id_error.len > 0);
    let _, invalid_payload_error = new_session_state(SESSION_ID, "[]");
    assert(invalid_payload_error.len > 0);
    var invalid_utf8_payload: u8[>..] = [];
    invalid_utf8_payload.append("{\"value\":\"");
    invalid_utf8_payload.push(0xC0);
    invalid_utf8_payload.append("\"}");
    let _, invalid_utf8_error = new_session_state(SESSION_ID, invalid_utf8_payload);
    assert(invalid_utf8_error.len > 0);
    var valid_utf8_payload: u8[>..] = [];
    valid_utf8_payload.append("{\"text\":\"");
    valid_utf8_payload.push(0xC3);
    valid_utf8_payload.push(0xA9);
    valid_utf8_payload.push(0xE2);
    valid_utf8_payload.push(0x82);
    valid_utf8_payload.push(0xAC);
    valid_utf8_payload.push(0xF0);
    valid_utf8_payload.push(0x9F);
    valid_utf8_payload.push(0x8C);
    valid_utf8_payload.push(0x8D);
    valid_utf8_payload.append("\"}");
    var unicode_session, unicode_error = new_session_state(SESSION_ID, valid_utf8_payload);
    assert(unicode_error.len == 0);
    let unicode_json, unicode_found, unicode_read_error = session_get_json(unicode_session, "text");
    assert(unicode_read_error.len == 0);
    assert(unicode_found);
    var expected_unicode: u8[>..] = [];
    expected_unicode.push('"');
    expected_unicode.push(0xC3);
    expected_unicode.push(0xA9);
    expected_unicode.push(0xE2);
    expected_unicode.push(0x82);
    expected_unicode.push(0xAC);
    expected_unicode.push(0xF0);
    expected_unicode.push(0x9F);
    expected_unicode.push(0x8C);
    expected_unicode.push(0x8D);
    expected_unicode.push('"');
    assert(unicode_json == expected_unicode);

    var invalid_surrogate_payload: u8[>..] = [];
    invalid_surrogate_payload.append("{\"value\":\"");
    invalid_surrogate_payload.push(0xED);
    invalid_surrogate_payload.push(0xA0);
    invalid_surrogate_payload.push(0x80);
    invalid_surrogate_payload.append("\"}");
    let _, invalid_surrogate_error = new_session_state(SESSION_ID, invalid_surrogate_payload);
    assert(invalid_surrogate_error.len > 0);
    var invalid_utf8_value: u8[>..] = [];
    invalid_utf8_value.push('"');
    invalid_utf8_value.push(0x80);
    invalid_utf8_value.push('"');
    assert(session_put_json(session, "invalid-utf8", invalid_utf8_value).len > 0);

    print("session state test ok");
}
