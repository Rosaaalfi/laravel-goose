import plod from "github.com/kaitk/plod@v0.5.13";

fn handle(cx) {
    plod::routes(cx) {
        cx =>
        plod::get(cx, "/api/health") {
            plod::text(cx, 200, "ready");
        };
        plod::get(cx, "/api/greeting/:name") {
            plod::text(cx, 200, str("Hello, ", plod::param(cx, "name"), "!"));
        };
    };
}
