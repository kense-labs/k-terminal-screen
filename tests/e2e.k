import std;
import terminal_screen from "..";
fn main() {
    var a = terminal_screen::Screen { .. }; var b = terminal_screen::Screen { .. };
    assert(terminal_screen::resize(a, 4, 2) == 0 && terminal_screen::resize(b, 1, 1) == 0);
    assert(terminal_screen::input(a, "中") == 0 && terminal_screen::input(a, "K") == 0);
    assert(terminal_screen::input(a, "\x1b[<0;2;2M") == 0 && terminal_screen::input(a, "文") == 0);
    var snap = str(""); terminal_screen::snapshot(a, snap); assert(snap[..] == "中K \n 文 ");
    assert(terminal_screen::screen_diagnostic(terminal_screen::input(a, "\x1b[<0;3;")) == "invalid input event");
    assert(terminal_screen::input(a, "\x1b[D") == 0 && terminal_screen::input(a, "X") == 0);
    assert(terminal_screen::write_cell(b, 0, 0, "中") == 1 && b.cells[0] == 32);
    assert(terminal_screen::input(b, "\xe4\xb8") == 2 && terminal_screen::input(b, "Y") == 0);
    var edited = str(""); terminal_screen::snapshot(a, edited); assert(edited[..] == "中K \n  X ");
    assert(terminal_screen::resize(a, 1, 2) == 0 && terminal_screen::resize(a, 4, 2) == 0);
    var empty = str(""); terminal_screen::snapshot(a, empty); assert(empty[..] == "    \n    " && b.cells[0] == 89);
    print("E2E OK");
}
