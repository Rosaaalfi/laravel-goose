import std;
import http from "github.com/kaitk/goose-http@v0.5.20";
import plod from "github.com/kaitk/plod@v0.5.13";

fn handle(cx) {
    plod::routes(cx) {
        cx =>
        plod::get(cx, "/cookie/set") {
            http::start(cx.out, 200);
            assert(plod::set_cookie(cx, http::Cookie { name: "theme", value: "dark", path: "/api", http_only: true }));
            http::finish(cx.out, http::TEXT, "cookie set");
        };
        plod::get(cx, "/cookie/show") {
            let theme, found = plod::cookie(cx, "theme");
            plod::require(cx, "theme", found);
            plod::text(cx, 200, str("theme=", theme));
        };
    };
}

fn main() {
    let set = plod::serve_one("GET /cookie/set HTTP/1.1\r\n\r\n") {
        cx => handle(cx)
    };
    assert(find(set, "Set-Cookie: theme=dark") >= 0);
    assert(find(set, "HttpOnly") >= 0);

    let show = plod::serve_one("GET /cookie/show HTTP/1.1\r\nCookie: theme=dark\r\n\r\n") {
        cx => handle(cx)
    };
    assert(find(show, "theme=dark") >= 0);

    let missing = plod::serve_one("GET /cookie/show HTTP/1.1\r\n\r\n") {
        cx => handle(cx)
    };
    assert(find(missing, "400") >= 0);
    assert(find(missing, "theme: required") >= 0);

    print("cookie test ok");
}
