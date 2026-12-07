// Small byte/string helpers used by the Phase 1 foundation.
fn starts_with(s: u8[:], prefix: u8[:]) -> bool {
    if prefix.len > s.len { return false; }
    return s[..prefix.len] == prefix;
}

fn byte_len(s: u8[:]) -> i64 {
    return s.len;
}
