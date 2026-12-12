# k-error-panic

K0072 · 崩溃回调 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

显式 panic 入口用单线程上下文同步回调一次，交付完整链、当前索引和根因后调用 K abort。on_panic 可单独分发和检查重复调用，非法链不消耗回调。假定回调正常返回，不安装全局钩子，不捕获其他代码的断言、信号或进程崩溃。

## 使用与验证

在消费项目运行 `k add kense-labs/k-error-panic` 和 `k lock`，然后在源码中使用 `import error_panic;`。

[实现](error_panic.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

1–8 层链、索引 -1 至 8 和自环选项，每个上下文连续分发两次，检查次数、根因码、位置与失败保留。端到端另以纯 K 子进程核对三层异常回调的标准错误前缀和非零退出，以及两个上下文独立性。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
