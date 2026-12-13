# 有限域契约验证

- 实现提交 `56d411cc9370ce64697576c1f807111cd9fd8f96`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为合并镜像默认配置与运行时覆写生成 OCI 进程参数，并新增面向 Mirantis/cri-dockerd 的 k8s_* 容器命名往返编解码及面向 docker/docker Engine API 的容器创建 JSON 渲染与端口/环境校验。
- [独立判据及枚举](model.k) 生成 280 个观察值，期望为真的有 34 个，为假的有 246 个。
- 输入边界为保留原 216 项 OCI 运行参数合并判据，新增 32 项 cri-dockerd 命名编解码判据及 32 项 Docker 容器创建 JSON 判据，共 280 项。
- 契约文件 SHA-256 为 `310305d9055b5afff5ff023ffedcd0c52687157242df8c8a57356a1ca32ad0d2`。

## 结果

```text
states: 559 generated, 280 distinct, 0 left on queue, depth 2
actions (times enabled): Done=279 Evaluate=279
VERDICT: PASS
states: 561 generated, 281 distinct, 0 left on queue, depth 2
actions (times enabled): Done=280 Evaluate=280
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if port_host < 1 || port_host > 65535 || port_ctr < 1 || port_ctr > 65535 { return false; }` 改为 `    if false && (port_host < 1 || port_host > 65535 || port_ctr < 1 || port_ctr > 65535) { return false; }` 后，第 273 号观察值出现反例。预期 0，实际 1，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
