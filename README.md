# k-config-diff

K0209 · 配置差异 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

比较已解析点分键快照，区分新增、移除、值更改和可选的仅来源变化，复制前后值与层号行号。先检查两个快照，非法或重复键不追加。按旧键顺序再列新增项，未做嵌套结构比较或敏感值脱敏。

## 使用与验证

在消费项目运行 `k add kense-labs/k-config-diff` 和 `k lock`，然后在源码中使用 `import config_diff;`。

[实现](config_diff.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

四种前后字段状态、来源开关和三种有效性，独立以状态编号判断变化类别，核对空差异和失败保留。端到端另测多键顺序、错误行号、空配置及复制隔离。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
