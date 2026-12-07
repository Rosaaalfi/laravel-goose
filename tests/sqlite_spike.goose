import std;
import sqlite from "github.com/kaitk/goose-sqlite@v0.0.4";

fn main() {
    let failed = sqlite::run() {
        let db = sqlite::open(":memory:");
        sqlite::exec(db, "CREATE TABLE note (id INTEGER PRIMARY KEY, text TEXT)");
        let ins = sqlite::prepare(db, "INSERT INTO note (text) VALUES (?)");
        sqlite::bind_text(ins, 1, "hello");
        sqlite::step(ins);
        sqlite::finalize(ins);

        let q = sqlite::prepare(db, "SELECT id, text FROM note");
        while sqlite::step(q) {
            var text: u8[>..] = [];
            sqlite::column_text(q, 1, text);
            assert(sqlite::column_i64(q, 0) == 1);
            assert(text == "hello");
        }
        sqlite::finalize(q);
        sqlite::close(db);
    };
    for e in failed { print("sqlite error ", e.code, ": ", e.message); }
    assert(failed.len == 0);
    print("sqlite spike ok");
}
