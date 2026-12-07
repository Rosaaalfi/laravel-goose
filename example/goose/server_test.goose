import std;
import http from "github.com/kaitk/goose-http@v0.5.20";
import plod from "github.com/kaitk/plod@v0.5.13";
import .app;

fn main() {
    let health = plod::serve_one("GET /api/health HTTP/1.1\r\n\r\n") {
        cx => handle(cx)
    };
    assert(find(health, "200 OK") >= 0);
    assert(find(health, "ready") >= 0);

    let greeting = plod::serve_one("GET /api/greeting/Ada HTTP/1.1\r\n\r\n") {
        cx => handle(cx)
    };
    assert(find(greeting, "200 OK") >= 0);
    assert(find(greeting, "Hello, Ada!") >= 0);

    print("Svelte Goose example backend test ok");
}
