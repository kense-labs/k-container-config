# 运行配置生成接口草案

建议导入名为 `container_config`。以下为讨论用伪签名，未承诺 K ABI。

```text
build_config(input, options) -> Result
config_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 镜像或运行参数，首个夹具使用「为运行配置生成构造最小有效镜像或运行参数，调用 build_config。对照组覆盖本地镜像与短生命周期实例」 |
| 成功 | 返回对象状态及事件，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。启动失败后回收临时资源 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

## Docker Engine 容器创建请求与 cri-dockerd 命名（docker/docker、Mirantis/cri-dockerd）

- `cridocker_name_format`、`cridocker_name_parse`（`Mirantis/cri-dockerd`）：编解码 `k8s_<cname>_<pod>_<ns>_<uid>_<attempt>` 容器名，拒绝含下划线、控制字符或负尝试次数的字段。
- `docker_container_create_json(image, cmd, env_kv, port_host, port_ctr, out)`（`docker/docker` Engine API v1.44+）：渲染容器创建请求 JSON（含 `Image`、`Cmd`、`Env`、`ExposedPorts` 与 `HostConfig.PortBindings`），严格校验镜像名、环境变量格式与 1..65535 端口范围。
