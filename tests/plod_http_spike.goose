import http from "github.com/kaitk/goose-http@v0.5.20";
import plod from "github.com/kaitk/plod@v0.5.13";

fn handle(cx) {
    plod::routes(cx) {
        cx =>
        plod::get(cx, "/hello/:name") {
            plod::text(cx, 200, str("Hello, ", plod::param(cx, "name")));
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
