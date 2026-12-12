import std;
import codec_protobuf from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for id in 0..5 { for wire in 8 { for size in 9 {
        var src = str(""); src.push((id * 8 + wire) as u8);
        if wire == 2 { src.push(4); } for j in size { src.push(1); }
        var out: codec_protobuf::Field[>..] = []; var p = 0; let rc = codec_protobuf::parse_message(src, 0, out, p);
        let valid = id != 0 && ((wire == 0 && size == 1) || (wire == 1 && size == 8) || ((wire == 2 || wire == 5) && size == 4));
        let v: u64 = if wire == 0 { 1 } else if wire == 1 { 0x0101010101010101 } else if wire == 2 { 4 } else { 0x01010101 };
        let ok = if valid { out.len == 1 && out[0].bits == v && out[0].number == id && out[0].wire == wire && out[0].stop == src.len && p == src.len } else { out.len == 0 && p >= 0 && p <= src.len };
        law(k, valid, rc == 0, ok); k += 1;
    } } }
}
