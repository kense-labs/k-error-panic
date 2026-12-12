# 有限域契约验证

- 实现提交 `e665f84546c9dcf22ab8a83bb664051b64871a47`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为显式 panic 入口用单线程上下文同步回调一次，交付完整链、当前索引和根因后调用 K abort。on_panic 可单独分发和检查重复调用，非法链不消耗回调。假定回调正常返回，不安装全局钩子，不捕获其他代码的断言、信号或进程崩溃。
- [独立判据及枚举](model.k) 生成 160 个观察值，期望为真的有 36 个，为假的有 124 个。
- 输入边界为1–8 层链、索引 -1 至 8 和自环选项，每个上下文连续分发两次，检查次数、根因码、位置与失败保留。端到端另以纯 K 子进程核对三层异常回调的标准错误前缀和非零退出，以及两个上下文独立性。
- 契约文件 SHA-256 为 `636a9d1c7f111151f9aeabd570b5bcfabafda2d2fae378ae022878543137e9ea`。

## 结果

```text
states: 319 generated, 160 distinct, 0 left on queue, depth 2
actions (times enabled): Done=159 Evaluate=159
VERDICT: PASS
states: 321 generated, 161 distinct, 0 left on queue, depth 2
actions (times enabled): Done=160 Evaluate=160
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if hook.fired` 改为 `if !hook.fired` 后，第 0 号观察值出现反例。预期 0，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
