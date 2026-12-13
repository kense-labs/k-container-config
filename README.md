# k-container-config

K0966 · 运行配置生成 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

合并镜像默认配置与运行时覆写生成 OCI 进程参数，并新增面向 Mirantis/cri-dockerd 的 k8s_* 容器命名往返编解码及面向 docker/docker Engine API 的容器创建 JSON 渲染与端口/环境校验。

## 使用与验证

在消费项目运行 `k add kense-labs/k-container-config` 和 `k lock`，然后在源码中使用 `import container_config;`。

[实现](container_config.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

保留原 216 项 OCI 运行参数合并判据，新增 32 项 cri-dockerd 命名编解码判据及 32 项 Docker 容器创建 JSON 判据，共 280 项。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
