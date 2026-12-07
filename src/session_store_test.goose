import std;
import os;
import sqlite from "github.com/kaitk/goose-sqlite@v0.0.4";
import crypto from "../crypto";
import .session_store;

let SESSION_ID = "0123456789abcdefghijklmnopqrstuvwxyzABCD";
let DB_PATH = "target\\debug\\session-store-test.sqlite";

fn main() {
    delete_file(DB_PATH);
    var db = sqlite::Db {};
    let open_errors = sqlite::run() {
        db = sqlite::open(DB_PATH);
    };
    assert(open_errors.len == 0);

    var conn = sqlite::Conn {
        db:         db,
        statements: 0,
        stmts:      [0; sqlite::STATEMENTS],
        ends:       [0; sqlite::STATEMENTS],
        sql:        [],
    };
    assert(ensure_session_table(conn).len == 0);

    let payload = "{\"theme\":\"dark\"}";
    assert(save_session_payload(conn, SESSION_ID, payload, 1000, false).len == 0);
    let loaded, found, err = load_session_payload(conn, SESSION_ID, 1001, 1);
    assert(err.len == 0);
    assert(found);
    assert(loaded == payload);
    let _, long_lifetime, long_lifetime_error = load_session_payload(conn, SESSION_ID, 1001, 9223372036854775807);
    assert(long_lifetime_error.len == 0);
    assert(long_lifetime);

    assert(sqlite::close(conn));
    let reopen_errors = sqlite::run() {
        db = sqlite::open(DB_PATH);
    };
    assert(reopen_errors.len == 0);
    conn = sqlite::Conn {
        db:         db,
        statements: 0,
        stmts:      [0; sqlite::STATEMENTS],
        ends:       [0; sqlite::STATEMENTS],
        sql:        [],
    };
    let persisted, persisted_found, persist_error = load_session_payload(conn, SESSION_ID, 1001, 1);
    assert(persist_error.len == 0);
    assert(persisted_found);
    assert(persisted == payload);

    let _, at_boundary, boundary_error = load_session_payload(conn, SESSION_ID, 1001, 1);
    assert(boundary_error.len == 0);
    assert(at_boundary);
    let _, expired, expired_error = load_session_payload(conn, SESSION_ID, 1002, 1);
    assert(expired_error.len == 0);
    assert(!expired);

    assert(save_session_payload(conn, SESSION_ID, "{\"theme\":\"light\"}", 1001, true).len == 0);
    let updated, updated_found, update_error = load_session_payload(conn, SESSION_ID, 1002, 1);
    assert(update_error.len == 0);
    assert(updated_found);
    assert(updated == "{\"theme\":\"light\"}");

    let absent_id = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa";
    assert(save_session_payload(conn, absent_id, "stale", 1000, true).len == 0);
    let _, absent, absent_error = load_session_payload(conn, absent_id, 1001, 60);
    assert(absent_error.len == 0);
    assert(!absent);

    let removed, cleanup_error = collect_expired_sessions(conn, 1002);
    assert(cleanup_error.len == 0);
    assert(removed == 1);
    assert(save_session_payload(conn, SESSION_ID, payload, 1002, false).len == 0);
    assert(destroy_session(conn, SESSION_ID).len == 0);
    let _, destroyed, destroy_error = load_session_payload(conn, SESSION_ID, 1002, 60);
    assert(destroy_error.len == 0);
    assert(!destroyed);

    assert(save_session_payload(conn, "bad'; DROP TABLE sessions;--", "x", 1000, false).len > 0);
    let _, invalid, invalid_error = load_session_payload(conn, "bad'; DROP TABLE sessions;--", 1000, 60);
    assert(!invalid);
    assert(invalid_error.len > 0);
    assert(ensure_session_table(conn).len == 0);

    var oversized: u8[>..] = [];
    for i in 1048577 { oversized.push('x'); }
    assert(save_session_payload(conn, absent_id, oversized, 1000, false).len > 0);

    assert(sqlite::close(conn));
    assert(delete_file(DB_PATH));
    print("session store test ok");
}
