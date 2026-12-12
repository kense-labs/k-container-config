# k-container-config

K0966 · 运行配置生成 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

从镜像 config 和覆盖参数生成 OCI process 的 args、env、cwd 三个字段。command 与 args 分别替换 Entrypoint 与 Cmd，显式空数组或 null 清除对应段。环境同名项后者覆盖并保留位置，工作目录须为绝对路径。禁止 NUL，不进行 shell 展开。仅生成进程片段，不处理权限、挂载或启动实例。

## 使用与验证

在消费项目运行 `k add kense-labs/k-container-config` 和 `k lock`，然后在源码中使用 `import container_config;`。

[实现](container_config.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

四种命令、三种参数、三种环境、两种目录和三档字节预算，按独立预期字符串检查序列化和失败输出保留。另测空值、重复键、多等号、引号、类型错误和交错重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
