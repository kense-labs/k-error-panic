import std;
import error_panic from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn sample(depth: i64, at: i64, fault: i64, k: i64) {
    var a: error_panic::Frame[>..] = []; for i in depth { a.push(error_panic::Frame { code: 17 + i, message: "x", line: i, cause: i - 1, .. }); }
    if fault == 1 { a[0].cause = 0; }
    var h = error_panic::Hook { .. }; var calls = 0; var seen = 0; var line = -1;
    fn report(f: const error_panic::Frame[:], index: i64, root: i64) { calls += 1; seen = f[root].code; line = f[index].line; }
    let rc = error_panic::on_panic(h, a, at, report); let again = error_panic::on_panic(h, a, at, report);
    let want = fault == 0 && at >= 0 && at < depth;
    var ok = !h.fired && calls == 0 && h.code == 0 && again == rc && rc == (if fault == 1 { 2 } else { 3 });
    if want { ok = h.fired && h.code == 17 && calls == 1 && seen == 17 && line == at && again == 4; }
    law(k, want, rc == 0, ok);
}
fn main() { var k = 0; for depth in 1..9 { for pos in 10 { for fault in 2 { sample(depth, pos - 1, fault, k); k += 1; } } } }
