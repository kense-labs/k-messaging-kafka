namespace messaging_kafka;
import std;
import .internal.messaging_kafka_core;

struct PartitionConsumer {
    partition:      i64 = 0,
    committed:      i64 = 0,
    pending_end:    i64 = 0,
    high_watermark: i64 = 0,
}

struct PollResult {
    ok:          bool = false,
    rc:          i64  = 0,
    polled:      i64  = 0,
    from_offset: i64  = 0,
    to_offset:   i64  = 0,
    committed:   i64  = 0,
}

inline fn new_consumer(partition: i64, committed: i64, high_watermark: i64) -> PartitionConsumer {
    return PartitionConsumer {
        partition:      partition,
        committed:      committed,
        pending_end:    committed,
        high_watermark: high_watermark,
    };
}

inline fn kafka_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_partition_or_batch_limit"; }
    if rc == 2 { return "unacknowledged_batch_pending"; }
    if rc == 3 { return "offset_out_of_watermark_range"; }
    return "unknown_kafka_error";
}

inline fn poll_records(st: PartitionConsumer&, max_records: i64) -> PollResult {
    if st.partition < 0 || max_records < 1 {
        return PollResult { ok: false, rc: 1, committed: st.committed, .. };
    }
    if st.committed < 0 || st.committed > st.high_watermark {
        return PollResult { ok: false, rc: 3, committed: st.committed, .. };
    }
    if st.pending_end > st.committed {
        return PollResult { ok: false, rc: 2, committed: st.committed, .. };
    }
    let avail = st.high_watermark - st.committed;
    let take = messaging_kafka_core::min_i64(avail, max_records);
    st.pending_end = st.committed + take;
    return PollResult {
        ok:          true,
        rc:          0,
        polled:      take,
        from_offset: st.committed,
        to_offset:   st.pending_end,
        committed:   st.committed,
    };
}

inline fn ack_batch(st: PartitionConsumer&, ack_ok: bool) -> bool {
    if ack_ok {
        st.committed = st.pending_end;
        return true;
    }
    // On ack failure, roll back pending_end so records are redelivered without advancing committed
    st.pending_end = st.committed;
    return false;
}
