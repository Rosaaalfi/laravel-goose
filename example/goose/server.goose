import http from "github.com/kaitk/goose-http@v0.5.20";
import plod from "github.com/kaitk/plod@v0.5.13";
import .app;

thread_fn worker(cfg: http::Config) {
    let e = plod::serve(cfg) {
        cx => handle(cx)
    };
    http::report(e);
}

fn main() {
    http::run(http::Config { port: 18081, .. }, worker);
}
