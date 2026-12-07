# Rust dynamic and macro constructs
- **Status:** open
- **Severity:** medium
- **Category:** design
- **Opened:** 2026-12-07 06:48 (UTC+7)
- **Closed:** -
- **Related:** [PORTING.md](../../PORTING.md), [Advanced todo](../../todos/open/port-advanced-integrations.md)
## Description
The reference uses dyn traits, Arc/Mutex/RefCell, async/futures, proc macros, inventory, and reflection. These have no one-to-one Goose equivalents.
## Reproduction
Search `_ref/rust-framework` for `dyn`, `Arc<`, `Mutex<`, `RefCell<`, `async fn`, proc-macro derives, and `inventory::`.
## Analysis / Workaround
Use fixed ADTs/enums, compile-time generics, explicit ownership, typed worker queues, static route tables, and explicit struct/function definitions.
## Resolution
Resolve module-by-module before public API changes; record exclusions or redesigns in PORTING.md.
