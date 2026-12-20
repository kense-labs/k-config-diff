# k-config-diff

K0209 · 配置差异 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

比较已解析点分键快照，区分新增、移除、值更改和可选的仅来源变化，复制前后值与层号行号。先检查两个快照，非法或重复键不追加。按旧键顺序再列新增项，未做嵌套结构比较或敏感值脱敏。

## 架构与安装

公开接口与实现位于 [`config_diff.k`](config_diff.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import config_diff;`：

```sh
k add kense-labs/k-config-diff --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](config_diff.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：四种前后字段状态、来源开关和三种有效性，独立以状态编号判断变化类别，核对空差异和失败保留。端到端另测多键顺序、错误行号、空配置及复制隔离。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
