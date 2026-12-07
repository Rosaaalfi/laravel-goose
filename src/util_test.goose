import std;
import .util;

fn main() {
    assert(starts_with("laravel-goose", "laravel"));
    assert(!starts_with("goose", "laravel"));
    assert(byte_len("bytes") == 5);
    print("util test ok");
}
