# Laravel Rust to Goose Port

## Inventory

| Area | Rust location | Rough size | Rust tests | Status |
|---|---|---:|---|---|
| Core/config/container | `_ref/rust-framework/src`, `crates/core` | ~41k lines | `tests/suite_core.rs`, core crate tests | not started |
| HTTP/requests/responses | `_ref/rust-framework/crates/http`, `src/http.rs` | ~40.6k lines | `tests/suite_http.rs`, HTTP crate tests | not started |
| Routing/middleware | `_ref/rust-framework/crates/http/src/routing`, middleware modules | included in HTTP | suite HTTP tests | not started |
| Validation | `_ref/rust-framework/crates/http/src/validation`, macros/validation | ~16k macros plus HTTP validation | `tests/suite_validation.rs` | not started |
| Session/cookies/CSRF | HTTP, `src/cookie.rs`, session modules/tests | included in HTTP/core | suite HTTP/authentication tests | not started |
| Auth/password reset/social verification | `_ref/rust-framework/src/auth`, HTTP auth | thousands of lines | `tests/authentication.rs`, `tests/authorization.rs` | not started |
| Password hashing | `_ref/rust-framework/crates/core/src/hash` | ~170 lines in module | `_ref/rust-framework/tests/hashing.rs` | not started |
| Database/ORM/migrations | `_ref/rust-framework/crates/database`, macros/database/model | ~36.8k lines | `tests/suite_database.rs`, database crate/tests | not started |
| Queue | `_ref/rust-framework/crates/queue` | ~9.9k lines | `tests/suite_queue.rs`, queue crate tests | not started |
| Cache | `_ref/rust-framework/crates/cache` | ~3.5k lines | cache crate/tests | not started |
| Events | `_ref/rust-framework/crates/events` | ~2k lines | events crate/tests | not started |
| Templates/views | `_ref/rust-framework/resources/views`, MiniJinja/HTTP integration | framework docs plus HTTP integration | suite HTTP/view tests | not started |
| CLI/console | `_ref/rust-framework/crates/console`, `src/foundation/console.rs` | ~5k lines plus foundation | console and suite tests | not started |
| Scheduling/workflows/search/notifications/Redis/Reverb | `crates/{schedule,workflow,search,notifications,redis,reverb}` | ~25k lines | crate tests and suite tests | not started |

Rust test areas: core, database, HTTP, queue, validation, panic locations, OpenTelemetry, tracing policy, relation cycles, model users, testing attributes, feature names.

## Proposed Porting Order

1. Utilities and config
2. HTTP transport and application routing via goose-http/Plod
3. Routing and middleware
4. Validation and session/cookie/CSRF
5. Auth, password hashing, and Argon2id
6. Database/ORM and migrations
7. Queue and cache
8. Events
9. Templates and CLI
10. Scheduling, workflows, search, notifications, Redis/Reverb, optional integrations

## Dependency Strategy

| Rust dependency | Goose decision | Reason |
|---|---|---|
| `laravel-*` workspace crates and proc-macro crates | port to Goose modules | Framework behavior is the source of truth; Rust macro generation will be replaced with explicit/static Goose definitions. |
| `bcrypt` | drop | Replaced by vendored P-H-C Argon2id C implementation. |
| `tokio`, `tokio-*`, `futures-util`, `async-stream`, `async-trait` | C/Goose threading or drop | Goose has threads and typed queues, not async futures. |
| `axum`, `tower`, `tower-http`, `hyper`-class dependencies | drop/replace | Rust HTTP stack is not callable from Goose; use goose-http and Plod. |
| `http`, `http-body`, `http-body-util`, `matchit` | port behavior selectively | Goose uses static/ADI route structures and explicit request/response structs. |
| `kaitk/goose-http@v0.5.20` | port dependency to Goose package | Verified Goose HTTP/1.1 server package with Windows IOCP support and thread workers. |
| `kaitk/plod@v0.5.13` | port dependency to Goose package | REST framework primitives closest to the Rust HTTP/routing/middleware surface. |
| `Lemon4ksan/goose-wing` | drop from core | Protocol engine and low-level stack are beyond the application framework's required dependency surface. |
| `Lemon4ksan/goose-edge` | drop from core | Reverse proxy/load-balancer product, not an application framework component. |
| `serde`, `serde_json`, `serde_urlencoded` | port/replace | Use Goose stdlib JSON/binary parsers and explicit encoders. |
| `rusqlite`, `tokio-postgres`, `mysql_async` | SQLite first via `goose-sqlite`; defer other engines | The goose-sqlite v0.0.4 Windows/MSVC in-memory CRUD feasibility spike passed; ORM and migrations remain unstarted. |
| `redis`, Redis async stack | C via `extern fn` or drop | Optional integration; require a separate driver decision. |
| `bcrypt`, `getrandom` | C Argon2/CSPRNG | Argon2id and OS CSPRNG via audited shim. |
| `base64`, `hex`, `hmac`, `sha1`, `sha2`, `md-5`, `subtle`, `aes`, `aes-gcm`, `cbc` | port or C only where needed | Implement only framework features that require them, avoiding broad crypto reimplementation. |
| `regex` | port to stdlib or drop | Goose stdlib regex may cover validation/routing needs. |
| `clap`, `console`, `comfy-table`, `cliclack`, `shlex` | port to explicit CLI code | Rust CLI UX can be mapped to Goose and stdlib I/O, but no proc-macro derive CLI. |
| `jiff`, `chrono`-style time deps | stdlib/time + explicit parsing | Use Goose stdlib OS time primitives and bounded parsers. |
| `uuid`, `ulid` | C or port | Generate explicit fixed-format IDs; target implementation can use C or OS entropy. |
| `url`, `percent-encoding`, `idna` | port/bounded URL module | Required for HTTP and routing URL behavior. |
| `aws-sdk-*`, `aws-smithy-*`, S3/SQS/SES | C or drop/optional | External cloud integrations are not Phase 1; drop until explicitly scoped. |
| `minijinja`, `inertia-laravel-rust`, `laravel-vite-rust` | drop or later port | Template/runtime assets are complex and can be excluded or redesigned by issue. |
| `opentelemetry-*`, `tracing-*` | drop/port later | Observability is secondary and not needed for the foundation. |
| `rustls`, `rustls-native-certs`, `webpki-roots`, `tokio-rustls`, `tokio-tungstenite` | C/extern or drop | TLS/WebSocket support is not Phase 1. |
| `inventory` | drop | Proc-macro/static registration has no Goose equivalent. |
| `zeroize` | C shim or drop | Password buffer wiping is handled by the Argon2 shim where the platform exposes it. |
| `tempfile`, `fake`, `rstest`, `reqwest`, `criterion`-style dev tools | drop | Replace with small Goose assertion roots and external parity tests. |

## Hard-to-Port Constructs

| Construct | Reference evidence | Proposed Goose design |
|---|---|---|
| `dyn Trait`, erased store/provider/factory traits | `Arc<dyn ErasedStore>`, `Arc<dyn ErasedDriver>`, `Box<dyn Future>` in cache, queue, workflow, auth | Fixed ADTs/enums for known implementations plus compile-time generics for per-app configurations. |
| `Arc`/`Mutex`/`RefCell` | Shared managers, caches, test providers, workflow stores | Explicit ownership for in-process state; typed queue/message passing and separate worker state for concurrency. |
| `async fn`/futures | Most HTTP, database, cache, auth, queue, workflow handlers | Thread workers and queue operations, or blocking C interop for each scoped operation. |
| Proc macros/derive macros | HTTP routes, database models, validation, queue macros | Static route tables and explicit structs/functions; no reflection or generated dynamic API. |
| Reflection/`Any` | Feature scopes and container internals | Known static types/ADTs and explicit configuration structs. |

## Hashing

The Rust reference uses bcrypt:

- `_ref/rust-framework/crates/core/src/hash/mod.rs`
- `_ref/rust-framework/src/hash.rs`
- `_ref/rust-framework/crates/core/src/config/hashing.rs`
- `_ref/rust-framework/tests/hashing.rs`

Observed behavior: default bcrypt cost 12, max password 72 bytes, `$2y$` hashes, verifies `$2a$`/`$2b$`, rejects non-bcrypt values, and rehashes after a successful check when cost differs. Stored bcrypt hashes therefore may need migration. The Rust reference does not use Argon2.

**Legacy compatibility decision:** the reference may store bcrypt hashes and needs a choice whether to verify them temporarily before an Argon2id rehash. No compatibility mode is implemented in this phase. This is an open question for before auth implementation.

## HTTP Decision

The local archive and stdlib do not contain a framework HTTP server module. The Rust crate with the same name is not importable from Goose.

Use the verified Goose packages:

- [goose-http](https://github.com/kaitk/goose-http) `v0.5.20` as the HTTP transport.
- [Plod](https://github.com/kaitk/plod) `v0.5.13` as the application routing/middleware framework.

Plod is built on goose-http and provides static routes, scopes, extractors, middleware, JSON errors, OpenAPI generation, cookies, multipart/upload handling, SSE, WebSockets, and worker lanes. Its database integration, sessions, and full rate limiting are not complete in its public status, so those features remain separate Phase 2 decisions.

The HTTP implementation will import these packages during Phase 2 rather than build an overlapping C socket/parser in `http/`. Reassess compatibility against the installed Goose `v2026.5` toolchain before integration.

[goose-wing](https://github.com/Lemon4ksan/goose-wing) is not a core dependency: it is a lower-level protocol engine. [goose-edge](https://github.com/Lemon4ksan/goose-edge) is not a core dependency: it is a reverse proxy/load balancer.

## Crypto

P-H-C Argon2 is a Git submodule from `https://github.com/P-H-C/phc-winner-argon2.git`, pinned at commit `f57e61e19229e23c4445b85494dbf7c07de721cb`. CI initializes submodules recursively. License: dual CC0 1.0 / Apache-2.0, at the user's option. Sources: `argon2.c`, `core.c`, `encoding.c`, `ref.c`, `blake2/blake2b.c`. Feasibility spike uses m=19456 KiB, t=2, p=1 and a 32-byte hash with a 16-byte random salt.

## Language Notes

Only constructs verified by the compiler or local samples are listed.

- `T[>..]`: grow-only owner; references remain valid while the array grows.
- `u8[:]`: read-only/borrowed byte view; `u8[>..]` is a mutable builder; `u8[]` is frozen.
- `.=`: binds or rebinds a reference; `=` copies fixed values.
- `return err from fn`: deep nested failures jump directly back to the named function.
- `thread_fn`: worker entry with no shared memory.
- `qget<T>()`/`qput(v)`: typed queues; values crossing threads must be flat.
- `extern fn`: binds Goose signatures to C symbols; slices arrive as `{data,len}` and builders arrive as `gs_rref`.
- Sidecar `.build`: declares `c_sources`, include paths, defines, libraries, and output names.

These notes were verified with the tour, JSON, threads, pool, C interop, and command-line samples, plus `goose check/run/build`.

## Design Decisions

- Bootstrap foundation uses no heap/GC model: arrays and builders are stack-owned or grow-only.
- HTTP and database implementations are scope-bounded and explicit; no Rust trait-object compatibility layer.
- Legacy bcrypt support will not be silently added.
- Argon2 raw extern declarations are contained in `crypto/`; framework code must use wrappers added in Phase 2.
- The application HTTP stack uses Plod and goose-http rather than a new framework-owned socket/parser.
- SQLite is the pragmatic first database target. The goose-sqlite v0.0.4 Windows/MSVC in-memory CRUD feasibility spike passed; ORM and migrations remain unstarted.

## Not Portable

- Rust proc-macro-generated route/model/validation APIs.
- Trait-object plugin registries and closures stored across calls.
- Async/Tokio code structure.
- Reflection and `Any` container resolution.

Each incompatibility will be recorded as an issue and replaced with an explicit static alternative.

## Build and Run

Commands:

- `goose version`
- `goose toolchain`
- `goose check src/main.goose`
- `goose run --debug src/main.goose`
- `goose build --debug src/main.goose`
- `powershell -ExecutionPolicy Bypass -File scripts/build.ps1`

Application build outputs:

- Debug: `target/debug/server.exe`
- Release: `target/releases/server.exe`

The 2026.5 toolchain detected MSVC 19.44.35230. In-process runs work. Native builds use `cl.exe` in Visual Studio Build Tools. Threaded and C-backed programs must be built with `goose build`.
