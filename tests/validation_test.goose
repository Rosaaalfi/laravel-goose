import std;
import http from "github.com/kaitk/goose-http@v0.5.20";
import plod from "github.com/kaitk/plod@v0.5.13";

fn handle(cx) {
    plod::routes(cx) {
        cx =>
        plod::get(cx, "/validate") {
            let count, found = plod::query_int(cx, "count");
            plod::require(cx, "count", found);
            plod::text(cx, 200, str("count=", count));
        };
    };
}

fn main() {
    let valid = plod::serve_one("GET /validate?count=7 HTTP/1.1\r\n\r\n") {
        cx => handle(cx)
    };
    assert(find(valid, "200 OK") >= 0);
    assert(find(valid, "count=7") >= 0);

    let missing = plod::serve_one("GET /validate HTTP/1.1\r\n\r\n") {
        cx => handle(cx)
    };
    assert(find(missing, "400") >= 0);
    assert(find(missing, "count: required") >= 0);

    let invalid = plod::serve_one("GET /validate?count=abc HTTP/1.1\r\n\r\n") {
        cx => handle(cx)
    };
    assert(find(invalid, "400") >= 0);
    assert(find(invalid, "count: integer") >= 0);

    print("validation test ok");
}
