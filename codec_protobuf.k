namespace codec_protobuf;

import std;

struct Field { number: i64, wire: i64, start: i64, payload: i64, stop: i64, bits: u64, depth: i64 }

inline fn protobuf_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "short read"; }
    if rc == 2 { return "varint overflow"; }
    if rc == 3 { return "invalid tag"; }
    if rc == 4 { return "group mismatch"; }
    return "group depth exceeded";
}

inline fn zigzag_encode(v: i64) -> u64 {
    return ((v << 1) ^ (v >> 63)) as u64;
}

inline fn zigzag_decode(v: u64) -> i64 {
    return ((v >> 1) as i64) ^ -((v & 1) as i64);
}

inline fn read_uint(s: const u8[:], p: i64&, v: u64&) -> i64 {
    let n = s.len;
    if p < 0 || p >= n { v = 0; return 1; }
    let c0 = s[p];
    if c0 < 128 {
        v = c0;
        p += 1;
        return 0;
    }
    v = (c0 & 127) as u64;
    p += 1;
    for i in 1..10 {
        if p >= n { return 1; }
        let c = s[p];
        if i == 9 && c > 1 { return 2; }
        p += 1;
        v |= ((c & 127) as u64) << (7 * i);
        if c < 128 { return 0; }
    }
    return 2;
}

fn parse_message(s: const u8[:], limit: i64, out: Field[>..]&, p: i64&) -> i64 {
    let base = out.len;
    var groups_stack: i64[64] = [0; 64];
    var groups_dyn: i64[>..] = [];
    var depth = 0;
    p = 0;
    let n = s.len;
    while p >= 0 && p < n {
        let start = p;
        var tag: u64 = 0;
        let rc = read_uint(s, p, tag);
        if rc != 0 {
            while out.len > base { out.pop(); }
            return rc;
        }
        if tag < 8 || tag > 4294967295 || (tag & 7) > 5 {
            p = start;
            while out.len > base { out.pop(); }
            return 3;
        }
        let wire = (tag & 7) as i64;
        let id = (tag >> 3) as i64;
        var payload = p;
        var bits: u64 = 0;
        var fdepth = depth;
        if wire == 0 || wire == 2 {
            let status = read_uint(s, p, bits);
            if status != 0 {
                while out.len > base { out.pop(); }
                return status;
            }
            if wire == 2 {
                payload = p;
                if bits > ((n - p) as u64) {
                    p = n;
                    while out.len > base { out.pop(); }
                    return 1;
                }
                p += bits as i64;
            }
        } else if wire == 3 {
            if depth >= limit {
                p = start;
                while out.len > base { out.pop(); }
                return 5;
            }
            if depth < 64 {
                groups_stack[depth] = id;
            } else {
                groups_dyn.push(id);
            }
            depth += 1;
        } else if wire == 4 {
            if depth == 0 {
                p = start;
                while out.len > base { out.pop(); }
                return 4;
            }
            let top = if depth <= 64 { groups_stack[depth - 1] } else { groups_dyn[depth - 65] };
            if top != id {
                p = start;
                while out.len > base { out.pop(); }
                return 4;
            }
            if depth > 64 { groups_dyn.pop(); }
            depth -= 1;
            fdepth = depth;
        } else if wire == 5 {
            if 4 > n - p {
                p = n;
                while out.len > base { out.pop(); }
                return 1;
            }
            bits = (s[p] as u64) | ((s[p + 1] as u64) << 8) | ((s[p + 2] as u64) << 16) | ((s[p + 3] as u64) << 24);
            p += 4;
        } else {
            if 8 > n - p {
                p = n;
                while out.len > base { out.pop(); }
                return 1;
            }
            bits = (s[p] as u64)
                | ((s[p + 1] as u64) << 8)
                | ((s[p + 2] as u64) << 16)
                | ((s[p + 3] as u64) << 24)
                | ((s[p + 4] as u64) << 32)
                | ((s[p + 5] as u64) << 40)
                | ((s[p + 6] as u64) << 48)
                | ((s[p + 7] as u64) << 56);
            p += 8;
        }
        out.push(Field { number: id, wire: wire, start: start, payload: payload, stop: p, bits: bits, depth: fdepth });
    }
    if depth != 0 {
        while out.len > base { out.pop(); }
        return 4;
    }
    return 0;
}

inline fn put(out: u8[>..]&, value: u64) {
    var v = value;
    while v >= 128 {
        out.push(((v & 127) | 128) as! u8);
        v >>= 7;
    }
    out.push(v as! u8);
}

inline fn write_varint_field(field_number: i64, value: u64, out: u8[>..]&) -> bool {
    if field_number < 1 || field_number > 536870911 { return false; }
    put(out, (field_number << 3) as u64);
    put(out, value);
    return true;
}

inline fn write_bytes_field(field_number: i64, data: const u8[:], out: u8[>..]&) -> bool {
    if field_number < 1 || field_number > 536870911 { return false; }
    put(out, ((field_number << 3) | 2) as u64);
    put(out, data.len as u64);
    out.append(data);
    return true;
}

inline fn write_fixed32_field(field_number: i64, value: u64, out: u8[>..]&) -> bool {
    if field_number < 1 || field_number > 536870911 || value > 4294967295 { return false; }
    put(out, ((field_number << 3) | 5) as u64);
    out.push(value as! u8);
    out.push((value >> 8) as! u8);
    out.push((value >> 16) as! u8);
    out.push((value >> 24) as! u8);
    return true;
}

inline fn write_fixed64_field(field_number: i64, value: u64, out: u8[>..]&) -> bool {
    if field_number < 1 || field_number > 536870911 { return false; }
    put(out, ((field_number << 3) | 1) as u64);
    out.push(value as! u8);
    out.push((value >> 8) as! u8);
    out.push((value >> 16) as! u8);
    out.push((value >> 24) as! u8);
    out.push((value >> 32) as! u8);
    out.push((value >> 40) as! u8);
    out.push((value >> 48) as! u8);
    out.push((value >> 56) as! u8);
    return true;
}

fn encode_message(src: const u8[:], fields: const Field[:], out: u8[>..]&) -> bool {
    var buf: u8[>..] = [];
    var groups: i64[>..] = [];
    for f in fields {
        if f.number < 1 || f.number > 536870911 || f.wire < 0 || f.wire > 5 { return false; }
        put(buf, ((f.number << 3) | f.wire) as u64);
        if f.wire == 0 {
            put(buf, f.bits);
        } else if f.wire == 2 {
            if f.payload < 0 || f.stop < f.payload || f.stop > src.len { return false; }
            put(buf, (f.stop - f.payload) as u64);
            buf.append(src[f.payload..f.stop]);
        } else if f.wire == 3 {
            groups.push(f.number);
        } else if f.wire == 4 {
            if groups.len == 0 || groups[groups.len - 1] != f.number { return false; }
            groups.pop();
        } else if f.wire == 5 {
            if f.bits > 4294967295 { return false; }
            buf.push(f.bits as! u8);
            buf.push((f.bits >> 8) as! u8);
            buf.push((f.bits >> 16) as! u8);
            buf.push((f.bits >> 24) as! u8);
        } else {
            buf.push(f.bits as! u8);
            buf.push((f.bits >> 8) as! u8);
            buf.push((f.bits >> 16) as! u8);
            buf.push((f.bits >> 24) as! u8);
            buf.push((f.bits >> 32) as! u8);
            buf.push((f.bits >> 40) as! u8);
            buf.push((f.bits >> 48) as! u8);
            buf.push((f.bits >> 56) as! u8);
        }
    }
    if groups.len != 0 { return false; }
    out.append(buf);
    return true;
}
