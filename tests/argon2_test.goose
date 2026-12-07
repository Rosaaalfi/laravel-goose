import std;
import crypto from "../crypto";
import crypto.kat;

fn main() {
    assert(crypto::official_kat_passes());

    let first, first_error = crypto::hash_password("correct horse battery staple");
    let second, second_error = crypto::hash_password("correct horse battery staple");
    assert(first_error.len == 0);
    assert(second_error.len == 0);
    assert(first.len > 0);
    assert(first != second);
    assert(crypto::verify_password("correct horse battery staple", first));
    assert(!crypto::verify_password("wrong password", first));
    assert(!crypto::needs_rehash(first));
    assert(crypto::needs_rehash("$argon2id$v=19$m=32,t=3,p=4$salt$hash"));
    assert(crypto::needs_rehash("$argon2id$v=19$m=19456,t=2,p=1$salt$"));
    assert(crypto::needs_rehash("not a hash"));

    let empty_hash, empty_error = crypto::hash_password("");
    assert(empty_error.len == 0);
    assert(crypto::verify_password("", empty_hash));

    var nul_password: u8[>..] = [];
    nul_password.push(65);
    nul_password.push(0);
    nul_password.push(66);
    let nul_hash, nul_error = crypto::hash_password(nul_password);
    assert(nul_error.len == 0);
    assert(crypto::verify_password(nul_password, nul_hash));
    assert(!crypto::verify_password("A", nul_hash));

    var max_password: u8[>..] = [];
    for i in 1024 { max_password.push(97); }
    let max_hash, max_error = crypto::hash_password(max_password);
    assert(max_error.len == 0);
    assert(crypto::verify_password(max_password, max_hash));

    var long_password: u8[>..] = [];
    for i in 1025 { long_password.push(97); }
    let rejected_hash, long_error = crypto::hash_password(long_password);
    assert(rejected_hash.len == 0);
    assert(long_error.len > 0);
    assert(!crypto::verify_password(long_password, first));

    print("Argon2id wrapper test ok");
}
