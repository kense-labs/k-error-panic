import std;
import error_panic from "..";
import os;
fn main() {
    let frames = [error_panic::Frame { code: 12, message: "root", .. }];
    var calls = 0; fn report(a: const error_panic::Frame[:], at: i64, root: i64) { assert(a[root].message[..] == "root" && at == 0); calls += 1; }
    var h = error_panic::Hook { .. }; var b = error_panic::Hook { .. };
    assert(error_panic::on_panic(h, frames[..], 0, report) == 0 && calls == 1);
    assert(error_panic::panic_diagnostic(error_panic::on_panic(h, frames[..], 0, report)) == "already reported" && calls == 1);
    assert(error_panic::on_panic(b, frames[..], 1, report) == 3 && !b.fired && calls == 1);
    assert(error_panic::on_panic(b, frames[..], 0, report) == 0 && calls == 2);
    let id = proc_spawn_ex("k\x00run\x00tests/child.k\x00\x00", "", "", true, "", false, true); assert(id > 0);
    var err = str(""); let code = proc_wait(id); while proc_read_err(id, err, 8192) > 0 {} proc_close(id);
    let marker = "callback 5 disk 3\n"; assert(code != 0 && err.len >= marker.len && err[0..marker.len] == marker);
    print("E2E OK");
}
