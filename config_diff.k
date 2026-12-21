namespace config_diff;
import std;

struct Entry { key: u8[..127] = "", value: u8[..1023] = "", layer: i64 = 0, line: i64 = 0 }
struct Problem { key: u8[..127] = "", line: i64 = 0, layer: i64 = 0 }
// kind 1 added, 2 removed, 3 changed value, 4 changed provenance only.
struct Change { kind: i64, before: Entry = Entry { .. }, after: Entry = Entry { .. } }

inline fn problem(err: Problem&, key: const u8[:], line: i64, layer: i64, code: i64) -> i64 {
    err.key = key[0..(if key.len > 127 { 127 } else { key.len })];
    err.line = line;
    err.layer = layer;
    return code;
}

inline fn valid_key(key: const u8[:]) -> bool {
    if key.len == 0 || key.len > 127 { return false; }
    var first = true;
    for c in key {
        if c == 46 { if first { return false; } first = true; continue; }
        if c != 95 && !ascii::is_alpha(c) && (first || (c != 45 && !ascii::is_digit(c))) { return false; }
        first = false;
    }
    return !first;
}

inline fn lookup(rows: const Entry[:], key: const u8[:]) -> i64 {
    for i in rows.len {
        if rows[i].key[..] == key { return i; }
    }
    return -1;
}

inline fn check_rows(rows: const Entry[:], err: Problem&) -> i64 {
    for i in rows.len {
        if rows[i].layer < 0 || rows[i].line < 0 || !valid_key(rows[i].key[..]) || contains(rows[i].value[..], 0) {
            return problem(err, rows[i].key[..], rows[i].line, rows[i].layer, 1);
        }
        if lookup(rows[0..i], rows[i].key[..]) >= 0 {
            return problem(err, rows[i].key[..], rows[i].line, rows[i].layer, 2);
        }
    }
    return 0;
}

inline fn diff_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid field"; }
    return "duplicate key";
}

inline fn kind_name(kind: i64) -> const u8[:] {
    if kind == 1 { return "added"; }
    if kind == 2 { return "removed"; }
    if kind == 3 { return "changed"; }
    if kind == 4 { return "provenance"; }
    return "unknown";
}

inline fn count_kind(changes: const Change[:], kind: i64) -> i64 {
    var n = 0;
    for i in changes.len {
        if changes[i].kind == kind { n += 1; }
    }
    return n;
}

inline fn find_change(changes: const Change[:], key: const u8[:]) -> i64 {
    for i in changes.len {
        let k = if changes[i].kind == 1 { changes[i].after.key[..] } else { changes[i].before.key[..] };
        if k == key { return i; }
    }
    return -1;
}

inline fn has_changes(old: const Entry[:], current: const Entry[:], sources: bool) -> bool {
    if old.len != current.len { return true; }
    for i in old.len {
        let index = lookup(current, old[i].key[..]);
        if index < 0 { return true; }
        if old[i].value[..] != current[index].value[..] { return true; }
        if sources && (old[i].layer != current[index].layer || old[i].line != current[index].line) { return true; }
    }
    return false;
}

fn diff_keys(old: const Entry[:], current: const Entry[:], sources: bool, out: Change[>..]&, err: Problem&) -> i64 {
    let left = check_rows(old, err);
    if left != 0 { return left; }
    let right = check_rows(current, err);
    if right != 0 { return right; }
    for i in old.len {
        let index = lookup(current, old[i].key[..]);
        if index < 0 {
            out.push(Change { kind: 2, before: old[i], .. });
            continue;
        }
        if old[i].value[..] != current[index].value[..] {
            out.push(Change { kind: 3, before: old[i], after: current[index] });
        } else if sources && (old[i].layer != current[index].layer || old[i].line != current[index].line) {
            out.push(Change { kind: 4, before: old[i], after: current[index] });
        }
    }
    for i in current.len {
        if lookup(old, current[i].key[..]) < 0 {
            out.push(Change { kind: 1, after: current[i], .. });
        }
    }
    return 0;
}
