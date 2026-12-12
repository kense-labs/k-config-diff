# 有限域契约验证

- 实现提交 `8abf41a250bd1e23a15e034054a8e02bf952364b`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为比较已解析点分键快照，区分新增、移除、值更改和可选的仅来源变化，复制前后值与层号行号。先检查两个快照，非法或重复键不追加。按旧键顺序再列新增项，未做嵌套结构比较或敏感值脱敏。
- [独立判据及枚举](model.k) 生成 96 个观察值，期望为真的有 32 个，为假的有 64 个。
- 输入边界为四种前后字段状态、来源开关和三种有效性，独立以状态编号判断变化类别，核对空差异和失败保留。端到端另测多键顺序、错误行号、空配置及复制隔离。
- 契约文件 SHA-256 为 `bbf44ac10d9fc1013e2e514caaa1df2c5b2ba756283e05e324054b6b437ff58a`。

## 结果

```text
states: 191 generated, 96 distinct, 0 left on queue, depth 2
actions (times enabled): Done=95 Evaluate=95
VERDICT: PASS
states: 193 generated, 97 distinct, 0 left on queue, depth 2
actions (times enabled): Done=96 Evaluate=96
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `else if sources &&` 改为 `else if !sources &&` 后，第 42 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
