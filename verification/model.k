import std;
import terminal_screen from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    let events = ["Z", "中", "\x1b[", "\xe4\xb8", "ab"];
    for n in 6 { for pos in 8 { for mode in 5 {
        var s = terminal_screen::Screen { .. }; let width = n + 1;
        assert(terminal_screen::resize(s, width, 1) == 0);
        let rc = terminal_screen::write_cell(s, pos, 0, events[mode]);
        let want = (mode == 0 && pos < width) || (mode == 1 && pos < n);
        var ok = true;
        for j in 8 {
            var val = 32;
            if want && j == pos { val = if mode == 0 { 90 } else { 20013 }; }
            if want && mode == 1 && j == pos + 1 { val = -1; }
            ok = ok && s.cells[j] == val;
        }
        law(k, want, rc == 0, ok && s.x == 0 && s.y == 0); k += 1;
    } } }
}
