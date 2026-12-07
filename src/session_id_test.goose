import std;
import crypto from "../crypto";
import .session_id;

fn main() {
    let random, random_error = crypto::random_bytes(64);
    assert(random_error.len == 0);
    assert(random.len == 64);
    let _, negative_length_error = crypto::random_bytes(-1);
    assert(negative_length_error.len > 0);
    let _, oversized_length_error = crypto::random_bytes(129);
    assert(oversized_length_error.len > 0);

    let first, first_error = new_session_id();
    let second, second_error = new_session_id();
    assert(first_error.len == 0);
    assert(second_error.len == 0);
    assert(valid_session_id(first));
    assert(valid_session_id(second));
    assert(first != second);

    assert(!valid_session_id(""));
    assert(!valid_session_id("a"));
    assert(!valid_session_id("0123456789abcdefghijklmnopqrstuvwxyzABC!"));
    print("session id test ok");
}
