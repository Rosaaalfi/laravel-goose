# Laravel Goose

Laravel Goose is an early-stage port of a Laravel-style Rust framework to
Goose, a memory-safe systems language. It is a work in progress and is not
ready for production use.

The current application example uses [Plod](https://github.com/kaitk/plod)
with [goose-http](https://github.com/kaitk/goose-http). Routing, middleware,
query validation, and cookie behavior have focused examples and tests.
The [Svelte frontend example](example/goose/README.md) shows a separate
JavaScript frontend calling a Goose API through Vite's development proxy.
SQLite session payload storage, OS-CSPRNG-backed session IDs, and raw-JSON
session-state operations have focused tests, including bounded dot-path reads,
writes, and removals through objects and arrays. Typed session values, flash
aging, request middleware, CSRF, authentication, the ORM, and framework-wide
feature parity are not implemented yet.

## Requirements

- Windows x64
- [Goose v2026.5](https://github.com/aardappel/goose/releases/tag/v2026.5)
- Visual Studio Build Tools with the C/C++ toolchain

Native builds need a C compiler. The current build and CI setup is tested on
Windows.

## Build and run

From PowerShell at the repository root:

```powershell
goose fetch http/server.goose
goose check src/main.goose
goose check http/server.goose
powershell -ExecutionPolicy Bypass -File scripts/build.ps1
.\target\debug\server.exe
```

The build script writes the checked executable to `target/debug/server.exe`
and the optimized executable to `target/releases/server.exe`. The example
server listens on port 18080.

## Release package

GitHub Actions builds a Windows x64 ZIP and SHA-256 checksum for each version
tag and attaches both files to the GitHub Release. To create a package locally
after building the release server:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/build.ps1
powershell -ExecutionPolicy Bypass -File scripts/package-release.ps1 -Version 0.1.0
```

The package is written to `target/releases/` and includes the server executable,
license, README, and `example/goose` sources.

## Tests

Run the routing, validation, and cookie checks with Goose debug checks enabled:

```powershell
goose run --debug tests/routing_test.goose
goose run --debug tests/validation_test.goose
goose run --debug tests/cookie_test.goose
goose run --debug example/goose/server_test.goose
```

Build the Svelte example with `npm.cmd ci` and `npm.cmd run build` from
`example/goose/frontend`; production assets are written to
`target/debug/goose-example-frontend`. See the
[example guide](example/goose/README.md) for the full local run steps.

SQLite has a CRUD feasibility test and a server-side session payload store
test. Argon2id hashing is available through a safe Goose wrapper; authentication
does not yet use it. These tests require a native build:

```powershell
git submodule update --init --recursive
goose fetch tests/sqlite_spike.goose
goose build --debug -o target/debug/sqlite_spike.exe tests/sqlite_spike.goose
.\target\debug\sqlite_spike.exe
goose build --debug -o target/debug/session_store_test.exe src/session_store_test.goose
.\target\debug\session_store_test.exe
goose build --debug -o target/debug/session_id_test.exe src/session_id_test.goose
.\target\debug\session_id_test.exe
goose build --debug -o target/debug/session_state_test.exe src/session_state_test.goose
.\target\debug\session_state_test.exe
goose build --debug -o target/debug/argon2_test.exe tests/argon2_test.goose
.\target\debug\argon2_test.exe
```

## Contributing

Read [CONTRIBUTION.md](CONTRIBUTION.md) before making changes.

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE).
