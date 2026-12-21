namespace mail_bounce_core;
import std;

inline fn parse_u(s: const u8[:]) -> i64 {
    if s.len == 0 || s.len > 3 { return -1; }
    var v: i64 = 0;
    for i in s.len {
        let c = s[i];
        if c < 48 || c > 57 { return -1; }
        v = v * 10 + (c - 48) as i64;
    }
    return v;
}

inline fn parse_dsn(code: const u8[:], cls: i64&, subj: i64&, det: i64&) -> bool {
    var d1: i64 = -1; var d2: i64 = -1;
    for i in code.len {
        if code[i] == 46 {
            if d1 < 0 { d1 = i; }
            else if d2 < 0 { d2 = i; }
            else { return false; }
        }
    }
    if d1 <= 0 || d2 <= d1 + 1 || d2 + 1 >= code.len { return false; }
    let a = parse_u(code[..d1]);
    let b = parse_u(code[d1 + 1..d2]);
    let c = parse_u(code[d2 + 1..]);
    if (a != 2 && a != 4 && a != 5) || b < 0 || b > 7 || c < 0 || c > 99 { return false; }
    cls = a; subj = b; det = c;
    return true;
}
