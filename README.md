# k-codec-protobuf

K0263 · 消息线格式 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 https://protobuf.dev/programming-guides/encoding/ 读写六类线格式，保留未知字段、重复字段和组边界。返回标签、深度、载荷范围及无符号位值。检查 64 位溢出和组嵌套。重新编码使用最短变长整数。未解释具体模式、打包元素及长度字段中的子消息。

## 使用与验证

在消费项目运行 `k add kense-labs/k-codec-protobuf` 和 `k lock`，然后在源码中使用 `import codec_protobuf;`。

[实现](codec_protobuf.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

五个字段编号、八种类型码与九种载荷长度，核对输出位值、读指针和失败不追加。另用 Python protobuf 6.33.6 FileDescriptorProto 与未知字段固定向量逐前缀切分、重编码、重放，并测试空消息、错配组和溢出。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
