import std;
import http from "github.com/kaitk/goose-http@v0.5.20";
import plod from "github.com/kaitk/plod@v0.5.13";

fn handle(cx) {
    plod::routes(cx) {
        cx =>
        plod::get(cx, "/health") {
            plod::text(cx, 200, "ok");
        };
        plod::scope(cx, "/api") {
            plod::get(cx, "/status") {
                plod::text(cx, 200, "ready");
            };
        };
        plod::get(cx, "/hello/:name") {
            plod::text(cx, 200, str("Hello, ", plod::param(cx, "name")));
        };
    };
}

fn main() {
    let health = plod::serve_one("GET /health HTTP/1.1\r\n\r\n") {
        cx => handle(cx)
    };
    assert(find(health, "200 OK") >= 0);
    assert(find(health, "ok") >= 0);

    let status = plod::serve_one("GET /api/status HTTP/1.1\r\n\r\n") {
        cx => handle(cx)
    };
    assert(find(status, "200 OK") >= 0);
    assert(find(status, "ready") >= 0);

    let missing = plod::serve_one("GET /missing HTTP/1.1\r\n\r\n") {
        cx => handle(cx)
    };
    assert(find(missing, "404") >= 0);
    print("routing test ok");
}
