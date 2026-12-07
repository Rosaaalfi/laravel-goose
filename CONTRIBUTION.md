# Contributing

Laravel Goose is an unfinished port. Contributions should preserve observable
behavior from the Rust reference while following Goose's memory-safety and
ownership rules.

## Before changing code

- Do not copy Rust implementation code without understanding its behavior.
- Check the open issues and todos under `docs/` before starting related work.

## Changes and tests

- Keep changes focused and use the existing Goose and C interop patterns.
- Add a changelog entry and update the related todo or issue for each
  completed change.
- Run relevant tests with `--debug`. For changes to the HTTP server, also run
  the build script:

  ```powershell
  goose run --debug tests/routing_test.goose
  goose run --debug tests/validation_test.goose
  goose run --debug tests/cookie_test.goose
  powershell -ExecutionPolicy Bypass -File scripts/build.ps1
  ```

- Do not add a dependency or a C boundary without documenting why and how it
  is constrained.

## Pull requests

Describe the behavior changed, the tests run, and any known limitations.
Link related issues and todos. Call out changes to public behavior or
unfinished compatibility work.
