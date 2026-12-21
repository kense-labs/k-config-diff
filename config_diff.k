namespace config_diff;
import std;
struct Entry { key: u8[..127] = "", value: u8[..1023] = "", layer: i64 = 0, line: i64 = 0 }
struct Problem { key: u8[..127] = "", line: i64 = 0, layer: i64 = 0 }
inline fn problem(err: Problem&, key: const u8[:], line: i64, layer: i64, code: i64) -> i64 {
    err.key = key[0..(if key.len > 127 { 127 } else { key.len })]; err.line = line; err.layer = layer; return code;
}
inline fn valid_key(key: const u8[:]) -> bool {
    if key.len == 0 || key.len > 127 { return false; }
    var first = true; for c in key {
        if c == 46 { if first { return false; } first = true; continue; }
        if c != 95 && !ascii::is_alpha(c) && (first || (c != 45 && !ascii::is_digit(c))) { return false; } first = false;
    }
    return !first;
}
inline fn lookup(rows: const Entry[:], key: const u8[:]) -> i64 {
    for i in rows.len { if rows[i].key[..] == key { return i; } } return -1;
}
fn check_rows(rows: const Entry[:], err: Problem&) -> i64 {
    for i in rows.len { let r = rows[i];
        if r.layer < 0 || r.line < 0 || !valid_key(r.key[..]) || contains(r.value[..], 0) { return problem(err, r.key[..], r.line, r.layer, 1); }
        if lookup(rows[0..i], r.key[..]) >= 0 { return problem(err, r.key[..], r.line, r.layer, 2); }
    } return 0;
}
// kind 1 added, 2 removed, 3 changed value, 4 changed provenance only.
struct Change { kind: i64, before: Entry = Entry { .. }, after: Entry = Entry { .. } }
inline fn diff_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid field"; } return "duplicate key"; }
fn diff_keys(old: const Entry[:], current: const Entry[:], sources: bool, out: Change[>..]&, err: Problem&) -> i64 {
    let left = check_rows(old, err); if left != 0 { return left; } let right = check_rows(current, err); if right != 0 { return right; }
    for a in old {
        let index = lookup(current, a.key[..]);
        if index < 0 { out.push(Change { kind: 2, before: a, .. }); continue; }
        let b = current[index]; if a.value[..] != b.value[..] { out.push(Change { kind: 3, before: a, after: b }); }
        else if sources && (a.layer != b.layer || a.line != b.line) { out.push(Change { kind: 4, before: a, after: b }); }
    }
    for b in current { if lookup(old, b.key[..]) < 0 { out.push(Change { kind: 1, after: b, .. }); } }
    return 0;
}
