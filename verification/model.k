import std;
import codec_protobuf from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    var src: u8[>..] = [];
    var out: codec_protobuf::Field[>..] = [];
    for id in 0..5 { for wire in 8 { for size in 9 {
        src.clear(); out.clear();
        src.push((id * 8 + wire) as u8);
        if wire == 2 { src.push(4); }
        for j in size { src.push(1); }
        var p = 0; let rc = codec_protobuf::parse_message(src, 0, out, p);
        let valid = id != 0 && ((wire == 0 && size == 1) || (wire == 1 && size == 8) || ((wire == 2 || wire == 5) && size == 4));
        let v: u64 = if wire == 0 { 1 } else if wire == 1 { 0x0101010101010101 } else if wire == 2 { 4 } else { 0x01010101 };
        let ok = if valid { out.len == 1 && out[0].bits == v && out[0].number == id && out[0].wire == wire && out[0].stop == src.len && p == src.len } else { out.len == 0 && p >= 0 && p <= src.len };
        law(k, valid, rc == 0, ok); k += 1;
    } } }
    for j in 16 {
        src.clear(); out.clear();
        let sv = j * 13 - 100;
        let ok1 = codec_protobuf::write_varint_field(1, codec_protobuf::zigzag_encode(sv), src)
            && codec_protobuf::write_fixed32_field(2, (j * 7) as u64, src);
        var p = 0;
        let rc = codec_protobuf::parse_message(src, 0, out, p);
        let post = ok1 && rc == 0 && out.len == 2 && codec_protobuf::zigzag_decode(out[0].bits) == sv && out[1].bits == ((j * 7) as u64);
        law(k, true, rc == 0, post); k += 1;
    }
}
