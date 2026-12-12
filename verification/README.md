# 有限域契约验证

- 实现提交 `c43fd695e0d807ae72016c7c83105aad2fa98c47`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为从镜像 config 和覆盖参数生成 OCI process 的 args、env、cwd 三个字段。command 与 args 分别替换 Entrypoint 与 Cmd，显式空数组或 null 清除对应段。环境同名项后者覆盖并保留位置，工作目录须为绝对路径。禁止 NUL，不进行 shell 展开。仅生成进程片段，不处理权限、挂载或启动实例。
- [独立判据及枚举](model.k) 生成 216 个观察值，期望为真的有 32 个，为假的有 184 个。
- 输入边界为四种命令、三种参数、三种环境、两种目录和三档字节预算，按独立预期字符串检查序列化和失败输出保留。另测空值、重复键、多等号、引号、类型错误和交错重放。
- 契约文件 SHA-256 为 `088ae8b09be322491f4afcd0070081c9ddeb5263f27e2b4c6305ac2a7cde2568`。

## 结果

```text
states: 431 generated, 216 distinct, 0 left on queue, depth 2
actions (times enabled): Done=215 Evaluate=215
VERDICT: PASS
states: 433 generated, 217 distinct, 0 left on queue, depth 2
actions (times enabled): Done=216 Evaluate=216
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `buf.len > budget` 改为 `buf.len >= budget` 后，第 1 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
