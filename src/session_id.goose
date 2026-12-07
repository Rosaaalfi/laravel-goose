import crypto from "../crypto";

let SESSION_ID_LENGTH = 40;
let SESSION_ID_ALPHABET = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";

fn valid_session_id(id: u8[:]) -> bool {
    if id.len != SESSION_ID_LENGTH { return false; }
    for c in id {
        if !((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9')) {
            return false;
        }
    }
    return true;
}

fn new_session_id() -> u8[], u8[] {
    var id: u8[>..] = [];
    for attempt in 16 {
        if id.len == SESSION_ID_LENGTH { return id, ""; }
        let bytes, err = crypto::random_bytes(64);
        if err.len > 0 { return [], err; }
        for byte in bytes {
            if byte < 248 {
                id.push(SESSION_ID_ALPHABET[byte % 62]);
                if id.len == SESSION_ID_LENGTH { break; }
            }
        }
    }
    if id.len != SESSION_ID_LENGTH { return [], "could not generate a session id"; }
    return id, "";
}
