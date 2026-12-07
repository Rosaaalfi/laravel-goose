import std;
import os;
import .config;

fn main() {
    let text, err = load_config_text("missing-config-file.txt");
    assert(text.len == 0);
    assert(err.len > 0);
    print("config test ok");
}
