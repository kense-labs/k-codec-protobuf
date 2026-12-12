import std;
import codec_protobuf from "..";
// Python protobuf 6.33.6 FileDescriptorProto(name='茶', dependency=['z'], public_dependency=[300])
// merged with unknown fields 31, 100, 101 and group 102, then SerializeToString().
fn main() {
    let s = "\x0a\x03茶\x1a\x01z\x50\xac\x02\xf8\x01\x81\x01\xa5\x06\x78\x56\x34\x12\xa9\x06\x01\x02\x03\x04\x05\x06\x07\x08\xb3\x06\x08\x01\xb4\x06";
    var out: codec_protobuf::Field[>..] = []; var p = 0;
    assert(codec_protobuf::parse_message("", 0, out, p) == 0 && out.len == 0);
    assert(codec_protobuf::parse_message(s, 1, out, p) == 0 && out.len == 9 && s[out[0].payload..out[0].stop] == "茶" && out[2].bits == 300 && out[3].number == 31 && out[4].bits == 305419896 && out[5].bits == 0x0807060504030201 && out[7].depth == 1);
    var copy = str(""); assert(codec_protobuf::encode_message(s, out, copy) && copy[..] == s);
    for i in s.len {
        var boundary = false; for f in out { if f.start == i && f.depth == 0 && f.wire != 4 { boundary = true; } }
        var cut: codec_protobuf::Field[>..] = []; let rc = codec_protobuf::parse_message(s[0..i], 1, cut, p); assert((rc == 0) == boundary && p <= i);
    }
    assert(codec_protobuf::protobuf_diagnostic(codec_protobuf::parse_message("\x08\xff\xff\xff\xff\xff\xff\xff\xff\xff\x02", 1, out, p)) == "varint overflow" && p == 10);
    assert(codec_protobuf::parse_message("\x0b\x14", 1, out, p) == 4 && p == 1 && out.len == 9);
    var again: codec_protobuf::Field[>..] = []; assert(codec_protobuf::parse_message(copy, 1, again, p) == 0 && again[5].bits == out[5].bits); print("E2E OK");
}
