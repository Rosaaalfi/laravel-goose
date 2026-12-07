// Argon2id C-interop feasibility spike. Raw externs stay in this module.
extern fn pw_hash(pw: const u8[:], out: u8[>..]&) -> i32;
extern fn pw_verify(encoded: const u8[:], pw: const u8[:]) -> i32;
extern fn pw_random(out: u8[>..]&) -> i32;

fn main() {
    var salt: u8[>..] = [];
    let random_result = pw_random(salt);
    assert(random_result == 16);
    assert(salt.len == 16);

    var hash: u8[>..] = [];
    let hash_result = pw_hash("correct horse battery staple", hash);
    assert(hash_result >= 0);
    assert(hash.len > 0);

    assert(pw_verify(hash, "correct horse battery staple") == 0);
    assert(pw_verify(hash, "wrong password") != 0);
    print("Argon2id spike ok");
}
