namespace crypto;

// No caller buffers; the C adapter uses fixed-size vector data and output.
// Returns 1 when the official P-H-C known-answer vector matches, otherwise 0.
extern fn pw_official_kat() -> i32;

fn official_kat_passes() -> bool {
    return pw_official_kat() == 1;
}
