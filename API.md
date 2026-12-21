# 消息线格式接口草案

建议导入名为 `codec_protobuf`。以下为讨论用伪签名，未承诺 K ABI。

```text
parse_message(s: const u8[:], limit: i64, out: Field[>..]&, p: i64&) -> i64
encode_message(src: const u8[:], fields: const Field[:], out: u8[>..]&) -> bool
read_uint(s: const u8[:], p: i64&, v: u64&) -> i64
zigzag_encode(v: i64) -> u64
zigzag_decode(v: u64) -> i64
write_varint_field(field_number: i64, value: u64, out: u8[>..]&) -> bool
write_bytes_field(field_number: i64, data: const u8[:], out: u8[>..]&) -> bool
write_fixed32_field(field_number: i64, value: u64, out: u8[>..]&) -> bool
write_fixed64_field(field_number: i64, value: u64, out: u8[>..]&) -> bool
protobuf_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模式与二进制片段，首个夹具使用「为消息线格式构造最小有效模式与二进制片段，调用 parse_message。对照组覆盖空记录、未知字段和多字节整数」 |
| 成功 | 返回类型值与偏移，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。截断输入不得越界读取 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
