namespace text_width;

import std;
import .data;

struct Decoder { seen: i64 = 0, start: i64 = 0, left: i64 = 0, low: u8 = 128, high: u8 = 191, failed: bool = false }
fn offset(d: Decoder&) -> i64 { return if d.failed || d.left > 0 { d.start } else { d.seen }; }
fn feed(d: Decoder&, s: const u8[:]) -> bool {
    if d.failed { return false; }
    for c in s {
        if d.left == 0 {
            d.start = d.seen;
            if c <= 127 {}
            else if c >= 194 && c <= 223 { d.left = 1; }
            else if c >= 224 && c <= 239 { d.left = 2; if c == 224 { d.low = 160; } if c == 237 { d.high = 159; } }
            else if c >= 240 && c <= 244 { d.left = 3; if c == 240 { d.low = 144; } if c == 244 { d.high = 143; } }
            else { d.failed = true; return false; }
        } else {
            if c < d.low || c > d.high { d.failed = true; return false; }
            d.left -= 1; d.low = 128; d.high = 191;
        }
        d.seen += 1;
    }
    return true;
}
fn finish(d: Decoder&) -> bool { if d.left != 0 { d.failed = true; } return !d.failed; }
fn valid(s: const u8[:]) -> bool { var d = Decoder { .. }; return feed(d, s) && finish(d); }

fn invalid_offset(s: const u8[:]) -> i64 {
    var d = Decoder { .. }; if feed(d, s) && finish(d) { return -1; } return offset(d);
}

fn cell_width(cp: i64) -> i64 {
    if cp < 32 || cp == 127 || (cp >= 128 && cp < 160) || cp > 1114111 || (cp >= 55296 && cp <= 57343) { return -1; }
    let cat = data::category(cp);
    if cat == 22 || cat == 23 || cat == 17 { return 0; }
    return 1 + data::wide(cp);
}
fn columns(s: const u8[:]) -> i64 {
    if !valid(s) { return -1; } var n = 0; each_utf8(s) { cp => let w = cell_width(cp); if w < 0 { n = -1; } else if n >= 0 { n += w; } }
    return n;
}
