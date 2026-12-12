# 有限域契约验证

- 实现提交 `773815dcc299aedd70e8d252d47622f8cc597940`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按 https://protobuf.dev/programming-guides/encoding/ 读写六类线格式，保留未知字段、重复字段和组边界。返回标签、深度、载荷范围及无符号位值。检查 64 位溢出和组嵌套。重新编码使用最短变长整数。未解释具体模式、打包元素及长度字段中的子消息。
- [独立判据及枚举](model.k) 生成 360 个观察值，期望为真的有 16 个，为假的有 344 个。
- 输入边界为五个字段编号、八种类型码与九种载荷长度，核对输出位值、读指针和失败不追加。另用 Python protobuf 6.33.6 FileDescriptorProto 与未知字段固定向量逐前缀切分、重编码、重放，并测试空消息、错配组和溢出。
- 契约文件 SHA-256 为 `2db0d2dcf5d019055cbd22a3a70634cf51ebbaa24be8e7afe2bf18084c62fede`。

## 结果

```text
states: 719 generated, 360 distinct, 0 left on queue, depth 2
actions (times enabled): Done=359 Evaluate=359
VERDICT: PASS
states: 721 generated, 361 distinct, 0 left on queue, depth 2
actions (times enabled): Done=360 Evaluate=360
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `<< (8 * i)` 改为 `<< (7 * i)` 后，第 89 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
