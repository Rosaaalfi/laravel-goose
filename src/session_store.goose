import sqlite from "github.com/kaitk/goose-sqlite@v0.0.4";
import .session_id;

// Keep one connection per worker; a SQLite connection must not be shared between threads.
let MAX_SESSION_PAYLOAD_BYTES = 1048576;

fn store_error(failed: sqlite::Error[]&, operation: const u8[:]) -> u8[] {
    for e in failed {
        return str("session ", operation, " failed (SQLite ", e.code, "): ", e.message);
    }
    return "";
}

fn ensure_session_table(conn: sqlite::Conn&) -> u8[] {
    let failed = sqlite::run() {
        sqlite::exec(conn, "CREATE TABLE IF NOT EXISTS sessions (id TEXT PRIMARY KEY NOT NULL, user_id INTEGER, ip_address TEXT, user_agent TEXT, payload TEXT NOT NULL, last_activity INTEGER NOT NULL)");
        sqlite::exec(conn, "CREATE INDEX IF NOT EXISTS sessions_last_activity_idx ON sessions(last_activity)");
    };
    return store_error(failed, "schema");
}

// Times are Unix seconds; activity at the expiry boundary remains valid.
fn load_session_payload(conn: sqlite::Conn&, id: u8[:], now: i64, lifetime_seconds: i64) -> u8[], bool, u8[] {
    var payload: u8[>..] = [];
    if !valid_session_id(id) { return payload, false, "invalid session id"; }
    if now < 0 || lifetime_seconds < 0 { return payload, false, "invalid session lifetime"; }
    let schema_error = ensure_session_table(conn);
    if schema_error.len > 0 { return payload, false, schema_error; }

    let active_since = if lifetime_seconds > now { 0 } else { now - lifetime_seconds };
    var found = false;
    let failed = sqlite::run() {
        sqlite::query(conn, "SELECT payload FROM sessions WHERE id = ? AND last_activity >= ?", id, active_since) { row =>
            sqlite::text(row, 0, payload);
            found = true;
        };
    };
    if failed.len > 0 { return payload, false, store_error(failed, "read"); }
    return payload, found, "";
}

// Existing writes update only: a request in flight during logout cannot recreate the row.
fn save_session_payload(conn: sqlite::Conn&, id: u8[:], payload: u8[:], last_activity: i64, existing: bool) -> u8[] {
    if !valid_session_id(id) { return "invalid session id"; }
    if payload.len > MAX_SESSION_PAYLOAD_BYTES { return "session payload exceeds 1 MiB"; }
    if last_activity < 0 { return "invalid session timestamp"; }
    let schema_error = ensure_session_table(conn);
    if schema_error.len > 0 { return schema_error; }

    let failed = sqlite::run() {
        if existing {
            sqlite::exec(conn, "UPDATE sessions SET payload = ?, last_activity = ? WHERE id = ?", payload, last_activity, id);
        } else {
            sqlite::exec(conn, "INSERT INTO sessions (id, payload, last_activity) VALUES (?, ?, ?) ON CONFLICT(id) DO UPDATE SET payload = excluded.payload, last_activity = excluded.last_activity", id, payload, last_activity);
        }
    };
    return store_error(failed, "write");
}

fn destroy_session(conn: sqlite::Conn&, id: u8[:]) -> u8[] {
    if !valid_session_id(id) { return "invalid session id"; }
    let schema_error = ensure_session_table(conn);
    if schema_error.len > 0 { return schema_error; }

    let failed = sqlite::run() {
        sqlite::exec(conn, "DELETE FROM sessions WHERE id = ?", id);
    };
    return store_error(failed, "delete");
}

fn collect_expired_sessions(conn: sqlite::Conn&, active_since: i64) -> i64, u8[] {
    if active_since < 0 { return 0, "invalid session timestamp"; }
    let schema_error = ensure_session_table(conn);
    if schema_error.len > 0 { return 0, schema_error; }

    var removed: i64 = 0;
    let failed = sqlite::run() {
        removed = sqlite::exec(conn, "DELETE FROM sessions WHERE last_activity < ?", active_since);
    };
    if failed.len > 0 { return 0, store_error(failed, "cleanup"); }
    return removed, "";
}
