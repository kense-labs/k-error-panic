import std;
import os;
import error_panic from "..";
fn report(frames: const error_panic::Frame[:], at: i64, root: i64) {
    write_stderr(str("callback ", frames[root].code, " ", frames[root].message[..], " ", frames[at].line, "\n")); flush_stderr();
}
fn main() {
    let frames = [error_panic::Frame { code: 5, message: "disk", .. }, error_panic::Frame { code: 7, message: "save", cause: 0, .. }, error_panic::Frame { code: 9, message: "run", cause: 1, line: 3, .. }];
    var hook = error_panic::Hook { .. }; error_panic::panic(hook, frames[..], 2, report);
}
