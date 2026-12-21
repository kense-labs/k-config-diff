import std;
import config_diff from "..";
fn main() {
    let a = [config_diff::Entry { key: "name", value: "a", .. }, config_diff::Entry { key: "db.port", value: "1", layer: 1, line: 5 }];
    var b = [config_diff::Entry { key: "db.port", value: "2", layer: 2, line: 9 }, config_diff::Entry { key: "debug", value: "true", .. }];
    var e = config_diff::Problem { .. };
    var out: config_diff::Change[>..] = [];
    assert(config_diff::has_changes(a[..], b[..], true) && !config_diff::has_changes(a[..], a[..], true));
    assert(config_diff::diff_keys(a[..], b[..], true, out, e) == 0 && out.len == 3 && out[0].kind == 2 && out[1].before.line == 5 && out[1].after.layer == 2 && out[2].kind == 1);
    assert(config_diff::kind_name(1) == "added" && config_diff::kind_name(2) == "removed" && config_diff::kind_name(3) == "changed" && config_diff::kind_name(4) == "provenance");
    assert(config_diff::count_kind(out[..], 1) == 1 && config_diff::count_kind(out[..], 2) == 1 && config_diff::count_kind(out[..], 3) == 1);
    assert(config_diff::find_change(out[..], "db.port") == 1 && config_diff::find_change(out[..], "debug") == 2 && config_diff::find_change(out[..], "missing") == -1);
    b[1].key = "db.port";
    b[1].line = 10;
    assert(config_diff::diff_diagnostic(config_diff::diff_keys(a[..], b[..], true, out, e)) == "duplicate key" && e.key[..] == "db.port" && e.line == 10 && out.len == 3 && out[2].after.key[..] == "debug");
    b[1].key = "debug";
    var replay: config_diff::Change[>..] = [];
    assert(config_diff::diff_keys(a[..], b[..], true, replay, e) == 0 && replay.len == 3 && replay[1].after.value[..] == "2");
    assert(config_diff::diff_keys(a[0..0], b[0..0], false, replay, e) == 0 && replay.len == 3);
    print("E2E OK");
}
