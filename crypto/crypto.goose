namespace crypto;

let MAX_RANDOM_BYTES = 128;

// The password is borrowed and capped at 1024 bytes; the output builder belongs
// to Goose. Returns encoded length, -1 when too long, and other negative values
// for invalid input, CSPRNG failure, or Argon2 failure.
extern fn pw_hash(pw: const u8[:], out: u8[>..]&) -> i32;

// Both input views are borrowed; each is length-checked in C. Returns 1 for a
// match and 0 for every mismatch or malformed input.
extern fn pw_verify(encoded: const u8[:], pw: const u8[:]) -> i32;

// The encoded hash is borrowed and capped at 511 bytes in C; returns 1 when
// the format or configured parameters should be replaced, otherwise 0.
extern fn pw_needs_rehash(encoded: const u8[:]) -> i32;

// The output builder belongs to Goose; C appends at most 128 random bytes.
// Returns 1 on success, -1 for an invalid length, and -2 if the OS CSPRNG fails.
extern fn pw_random(out: u8[>..]&, length: i64) -> i32;

fn random_bytes(length: i64) -> u8[], u8[] {
    var bytes: u8[>..] = [];
    if length < 0 || length > MAX_RANDOM_BYTES { return bytes, "random byte length must be between 0 and 128"; }
    let result = pw_random(bytes, length);
    if result != 1 { return [], "operating-system CSPRNG failed"; }
    return bytes, "";
}

fn hash_password(pw: u8[:]) -> u8[], u8[] {
    var encoded: u8[>..] = [];
    let result = pw_hash(pw, encoded);
    if result == -1 { return [], "password exceeds the maximum length"; }
    if result < 0 { return [], "Argon2id hashing failed"; }
    return encoded, "";
}

fn verify_password(pw: u8[:], encoded: u8[:]) -> bool {
    return pw_verify(encoded, pw) == 1;
}

fn needs_rehash(encoded: u8[:]) -> bool {
    return pw_needs_rehash(encoded) == 1;
}
