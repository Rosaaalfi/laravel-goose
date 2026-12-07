# Laravel Goose

Laravel Goose is an early-stage port of a Laravel-style Rust framework to
Goose, a memory-safe systems language. It is a work in progress and is not
ready for production use.

The current application example uses [Plod](https://github.com/kaitk/plod)
with [goose-http](https://github.com/kaitk/goose-http). Routing, middleware,
query validation, and cookie behavior have focused examples and tests. The
database, session and CSRF, authentication, and framework-wide feature parity
are not implemented yet.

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

## Tests

Run the routing, validation, and cookie checks with Goose debug checks enabled:

```powershell
goose run --debug tests/routing_test.goose
goose run --debug tests/validation_test.goose
goose run --debug tests/cookie_test.goose
```

The SQLite and Argon2id programs are feasibility spikes, not integrated
framework features. They require a native build:

```powershell
goose build --debug -o target/debug/sqlite_spike.exe tests/sqlite_spike.goose
.\target\debug\sqlite_spike.exe
goose build --debug -o target/debug/argon2_spike.exe crypto/argon2_spike.goose
.\target\debug\argon2_spike.exe
```

## Contributing

Read [CONTRIBUTION.md](CONTRIBUTION.md) before making changes.

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE).
