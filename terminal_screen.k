namespace terminal_screen;
import std;
import .internal.text_width;
struct Screen { w: i64 = 0, h: i64 = 0, x: i64 = 0, y: i64 = 0, cells: i64[4800] = [32; 4800], }
fn screen_diagnostic(rc: i64) -> const u8[:] {
    let msgs = ["ok", "outside screen", "invalid glyph", "invalid input event"];
    if rc < 0 || rc > 3 { return "unknown"; } return msgs[rc];
}
fn inside(s: const Screen&, x: i64, y: i64) -> bool {
    return x >= 0 && y >= 0 && x < s.w && y < s.h && s.w <= 120 && s.h <= 40;
}
fn resize(s: Screen&, w: i64, h: i64) -> i64 {
    if w < 1 || h < 1 || w > 120 || h > 40 { return 1; }
    var next = Screen { w: w, h: h, x: min(w - 1, s.x), y: min(h - 1, s.y), .. };
    for y in min(h, s.h) { for x in min(w, s.w) {
        let at = y * 120 + x;
        if x + 1 == w && x + 1 < s.w && s.cells[at + 1] == -1 { continue; }
        next.cells[at] = s.cells[at];
    } }
    s = next; return 0;
}
fn erase(s: Screen&, x: i64, y: i64) {
    if !inside(s, x, y) { return; }
    let i = y * 120 + x;
    if s.cells[i] == -1 && x > 0 { s.cells[i - 1] = 32; }
    if x + 1 < s.w && s.cells[i + 1] == -1 { s.cells[i + 1] = 32; }
    s.cells[i] = 32;
}
fn write_cell(s: Screen&, x: i64, y: i64, glyph: const u8[:]) -> i64 {
    if !inside(s, x, y) { return 1; }
    if glyph.len > 4 || !text_width::valid(glyph) { return 2; }
    var count = 0; var value = 0;
    each_utf8(glyph) { cp => count += 1; value = cp; }
    let width = text_width::cell_width(value);
    if count != 1 || width < 1 { return 2; }
    if x + width > s.w { return 1; }
    erase(s, x, y); if width == 2 { erase(s, x + 1, y); s.cells[y * 120 + x + 1] = -1; }
    s.cells[y * 120 + x] = value; return 0;
}
fn input(s: Screen&, event: const u8[:]) -> i64 {
    if event.len == 0 || event.len > 24 { return 3; }
    var x = s.x; var y = s.y;
    if event[0] != 27 { let rc = write_cell(s, x, y, event); if rc != 0 { return rc; } x = min(s.w - 1, x + text_width::columns(event)); }
    else if event == "\x1b[A" { y -= 1; }
    else if event == "\x1b[B" { y += 1; }
    else if event == "\x1b[C" { x += 1; }
    else if event == "\x1b[D" { x -= 1; }
    else if event.len >= 9 && event[0..5] == "\x1b[<0;" && event[event.len - 1] == 77 {
        let a, b, ok = split_once(event[5..event.len - 1], 59); if !ok || a.len > 3 || b.len > 3 { return 3; }
        for ch in a { if ch < 48 || ch > 57 { return 3; } } for ch in b { if ch < 48 || ch > 57 { return 3; } }
        let col, valid = parse_int(a); let row, good = parse_int(b); if !valid || !good { return 3; } x = col - 1; y = row - 1;
    } else { return 3; }
    if !inside(s, x, y) { return 1; } s.x = x; s.y = y; return 0;
}
fn snapshot(s: const Screen&, out: u8[>..]&) {
    for y in s.h { if y > 0 { out.append("\n"); } for x in s.w { let cp = s.cells[y * 120 + x]; if cp >= 0 { push_utf8(out, cp); } } }
}
