import std;
import mail_bounce from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let codes = ["2.0.0", "4.2.2", "4.4.1", "5.1.1", "5.1.2", "5.7.1", "3.0.0", "5.8.0", "bad", "5.1"];
    let exp_ok = [true, true, true, true, true, true, false, false, false, false];
    let cats = [0, 1, 1, 2, 2, 2, 0, 0, 0, 0];
    let sups = [false, false, false, true, true, false, false, false, false, false];
    for i in 10 {
        let r = mail_bounce::classify_bounce(codes[i]);
        let post = if exp_ok[i] {
            r.rc == 0 && r.category == cats[i] && r.retryable == (cats[i] == 1) && r.suppress_recipient == sups[i]
        } else {
            r.rc == 1 && !r.retryable && !r.suppress_recipient
        };
        law(i, exp_ok[i], r.ok, post);
    }
}
