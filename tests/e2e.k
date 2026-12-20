import std;
import messaging_kafka from "..";

fn main() {
    // 01: poll 3 records, fail ack (committed unchanged), re-poll and ack
    var c = messaging_kafka::new_consumer(0, 10, 15);
    let r1 = messaging_kafka::poll_records(c, 3);
    assert(r1.ok && r1.polled == 3 && r1.from_offset == 10 && r1.to_offset == 13 && r1.committed == 10);
    assert(!messaging_kafka::ack_batch(c, false));
    assert(c.committed == 10 && c.pending_end == 10);
    let r2 = messaging_kafka::poll_records(c, 3);
    assert(r2.ok && r2.polled == 3 && r2.from_offset == 10);
    assert(messaging_kafka::ack_batch(c, true) && c.committed == 13);

    // 02: diagnostics for unacked pending batch and invalid limit
    assert(messaging_kafka::poll_records(c, 2).ok);
    let e1 = messaging_kafka::poll_records(c, 2);
    assert(!e1.ok && e1.rc == 2 && messaging_kafka::kafka_diagnostic(e1.rc) == "unacknowledged_batch_pending");
    let e2 = messaging_kafka::poll_records(c, 0);
    assert(!e2.ok && e2.rc == 1 && messaging_kafka::kafka_diagnostic(e2.rc) == "invalid_partition_or_batch_limit");

    // 03: ack remaining and empty poll at high watermark
    assert(messaging_kafka::ack_batch(c, true) && c.committed == 15);
    let r3 = messaging_kafka::poll_records(c, 5);
    assert(r3.ok && r3.polled == 0 && r3.committed == 15);
    // diagnostic coverage
    assert(messaging_kafka::kafka_diagnostic(0) == "ok");
    assert(messaging_kafka::kafka_diagnostic(1) == "invalid_partition_or_batch_limit");
    assert(messaging_kafka::kafka_diagnostic(2) == "unacknowledged_batch_pending");
    assert(messaging_kafka::kafka_diagnostic(3) == "offset_out_of_watermark_range");
    assert(messaging_kafka::kafka_diagnostic(99) == "unknown_kafka_error");
    assert(messaging_kafka::kafka_diagnostic(-1) == "unknown_kafka_error");
    // edge coverage
    var bad_c = messaging_kafka::new_consumer(0, 20, 15);
    let e3 = messaging_kafka::poll_records(bad_c, 2);
    assert(!e3.ok && e3.rc == 3 && messaging_kafka::kafka_diagnostic(e3.rc) == "offset_out_of_watermark_range");
    print("E2E OK");
}
