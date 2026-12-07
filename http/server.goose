import http from "github.com/kaitk/goose-http@v0.5.20";
import plod from "github.com/kaitk/plod@v0.5.13";

fn handle(cx) {
    plod::timed(cx, false) {
        plod::routes(cx) {
            cx =>
            plod::get(cx, "/health") {
                plod::text(cx, 200, "ok");
            };
            plod::scope(cx, "/api") {
                plod::get(cx, "/status") {
                    plod::text(cx, 200, "ready");
                };
                plod::get(cx, "/validate") {
                    let count, found = plod::query_int(cx, "count");
                    plod::require(cx, "count", found);
                    plod::text(cx, 200, str("count=", count));
                };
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
            plod::get(cx, "/hello/:name") {
                plod::text(cx, 200, str("Hello, ", plod::param(cx, "name")));
            };
        };
    };
}

thread_fn worker(cfg: http::Config) {
    let e = plod::serve(cfg) {
        cx => handle(cx)
    };
    http::report(e);
}

fn main() {
    http::run(http::Config { port: 18080, .. }, worker);
}
