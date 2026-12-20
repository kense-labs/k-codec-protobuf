# k-codec-protobuf

K0263 · 消息线格式 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 https://protobuf.dev/programming-guides/encoding/ 读写六类线格式，保留未知字段、重复字段和组边界。返回标签、深度、载荷范围及无符号位值。检查 64 位溢出和组嵌套。重新编码使用最短变长整数。未解释具体模式、打包元素及长度字段中的子消息。

## 架构与安装

公开接口与实现位于 [`codec_protobuf.k`](codec_protobuf.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import codec_protobuf;`：

```sh
k add kense-labs/k-codec-protobuf --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](codec_protobuf.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：五个字段编号、八种类型码与九种载荷长度，核对输出位值、读指针和失败不追加。另用 Python protobuf 6.33.6 FileDescriptorProto 与未知字段固定向量逐前缀切分、重编码、重放，并测试空消息、错配组和溢出。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
