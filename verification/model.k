import std;
import messaging_kafka from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let hws = [10, 13, 20];
    let bats = [0, 3, 10];
    for pend in 2 {
        for hi in 3 {
            for bi in 3 {
                var c = messaging_kafka::new_consumer(0, 10, hws[hi]);
                if pend == 1 { c.pending_end = 11; }
                let r = messaging_kafka::poll_records(c, bats[bi]);
                let exp = bats[bi] >= 1 && pend == 0;
                let avail = hws[hi] - 10;
                let want = if avail > bats[bi] { bats[bi] } else { avail };
                let post = if exp {
                    r.rc == 0 && r.polled == want && c.committed == 10 && c.pending_end == 10 + want
                } else {
                    r.rc != 0 && c.committed == 10
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
