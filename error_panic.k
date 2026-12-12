namespace error_panic;
import std;
// A chain is stored root first. Cause points to an earlier frame or -1.
// Zero line and column mean that the source position is unavailable.
struct Frame { code: i64, message: u8[..255], file: u8[..127] = "", line: i64 = 0, column: i64 = 0, cause: i64 = -1 }
fn validate(frames: const Frame[:]) -> i64 {
    for i in frames.len { let f = frames[i];
        if f.code == 0 || f.message.len == 0 || f.line < 0 || f.column < 0 || (f.line == 0 && f.column != 0) { return 1; }
        if f.cause < -1 || f.cause >= i { return 2; }
    }
    return 0;
}
fn root_index(frames: const Frame[:], at: i64) -> i64 {
    var pos = at; if pos < 0 || pos >= frames.len { return -1; }
    while frames[pos].cause != -1 { let next = frames[pos].cause; if next < 0 || next >= pos { return -1; } pos = next; }
    return pos;
}
struct Hook { fired: bool = false, code: i64 = 0 }
fn panic_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 3 { return "unknown frame"; } if rc == 4 { return "already reported"; } return "invalid chain"; }
// Mark the invocation before calling user code. Use one Hook per failure context.
fn on_panic<Report>(hook: Hook&, frames: const Frame[:], at: i64) -> i64 {
    if hook.fired { return 4; }
    let rc = validate(frames); if rc != 0 { return rc; }
    let root = root_index(frames, at); if root < 0 { return 3; }
    hook.fired = true; hook.code = frames[root].code;
    Report(frames, at, root); return 0;
}
fn panic<Report>(hook: Hook&, frames: const Frame[:], at: i64) {
    let rc = on_panic(hook, frames, at, Report);
    if rc != 0 { abort("panic: diagnostic rejected"); }
    abort("panic: diagnostic delivered");
}
