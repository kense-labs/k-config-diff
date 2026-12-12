import std;
import config_diff from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0; let vals = ["", "x", "y", "x"]; let layers = [0, 1, 1, 2];
    for a in 4 { for b in 4 { for sources in 2 { for bad in 3 {
        var old: config_diff::Entry[>..] = []; var next: config_diff::Entry[>..] = [];
        if a > 0 { old.push(config_diff::Entry { key: "a", value: vals[a], layer: layers[a], line: 1 }); }
        if b > 0 { next.push(config_diff::Entry { key: "a", value: vals[b], layer: layers[b], line: 1 }); }
        if bad == 1 { next.push(config_diff::Entry { key: ".", line: 8, .. }); }
        if bad == 2 { for i in 2 { old.push(config_diff::Entry { key: "x", line: i + 6, .. }); } }
        var err = config_diff::Problem { .. }; var out: config_diff::Change[>..] = [];
        let rc = config_diff::diff_keys(old, next, sources == 1, out, err);
        var kind = 0; if a != b { if a == 0 { kind = 1; } else if b == 0 { kind = 2; } else if a == 2 || b == 2 { kind = 3; } else if sources == 1 { kind = 4; } }
        var ok = out.len == 0 && rc == bad && err.line == (if bad == 1 { 8 } else { 7 });
        if bad == 0 { ok = if kind == 0 { out.len == 0 } else { out.len == 1 && out[0].kind == kind && out[0].before.value[..] == vals[a] && out[0].after.value[..] == vals[b] }; }
        law(k, bad == 0, rc == 0, ok); k += 1;
    } } } }
}
