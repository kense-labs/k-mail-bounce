import std;
import mail_bounce from "..";

fn main() {
    // 01: classify 5.1.1 hard bounce (suppress), 4.2.2 soft bounce (retry), 2.0.0 delivered
    let r1 = mail_bounce::classify_bounce("5.1.1");
    assert(r1.ok && r1.category == 2 && !r1.retryable && r1.suppress_recipient);
    let r2 = mail_bounce::classify_bounce("4.2.2");
    assert(r2.ok && r2.category == 1 && r2.retryable && !r2.suppress_recipient);
    let r3 = mail_bounce::classify_bounce("2.0.0");
    assert(r3.ok && r3.category == 0 && !r3.retryable && !r3.suppress_recipient);

    // 02: diagnostics for invalid class 3.x.x and malformed string
    let e1 = mail_bounce::classify_bounce("3.1.1");
    assert(!e1.ok && e1.rc == 1 && mail_bounce::bounce_diagnostic(e1.rc) == "invalid_rfc3463_status_code");
    let e2 = mail_bounce::classify_bounce("5.9.1");
    assert(!e2.ok && e2.rc == 1);

    // 03: policy rejection 5.7.1 is hard bounce without address suppression
    let r4 = mail_bounce::classify_bounce("5.7.1");
    assert(r4.ok && r4.category == 2 && !r4.suppress_recipient);
    // diagnostic coverage
    assert(mail_bounce::bounce_diagnostic(0) == "ok");
    assert(mail_bounce::bounce_diagnostic(1) == "invalid_rfc3463_status_code");
    assert(mail_bounce::bounce_diagnostic(99) == "unknown_bounce_error");
    assert(mail_bounce::bounce_diagnostic(-1) == "unknown_bounce_error");
    print("E2E OK");
}
