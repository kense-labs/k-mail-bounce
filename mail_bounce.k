namespace mail_bounce;
import std;
import .internal.mail_bounce_core;

// Category: 0=delivered(2.x.x), 1=soft_bounce(4.x.x), 2=hard_bounce(5.x.x)
struct BounceClass {
    ok:                 bool = false,
    rc:                 i64  = 0,
    category:           i64  = 0,
    retryable:          bool = false,
    suppress_recipient: bool = false,
}

inline fn bounce_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_rfc3463_status_code"; }
    return "unknown_bounce_error";
}

inline fn classify_bounce(status_code: const u8[:]) -> BounceClass {
    var cls: i64 = 0; var subj: i64 = 0; var det: i64 = 0;
    if !mail_bounce_core::parse_dsn(status_code, cls, subj, det) {
        return BounceClass { ok: false, rc: 1, .. };
    }
    if cls == 2 {
        return BounceClass { ok: true, rc: 0, category: 0, retryable: false, suppress_recipient: false };
    }
    if cls == 4 {
        return BounceClass { ok: true, rc: 0, category: 1, retryable: true, suppress_recipient: false };
    }
    let suppress = cls == 5 && subj == 1;
    return BounceClass { ok: true, rc: 0, category: 2, retryable: false, suppress_recipient: suppress };
}
