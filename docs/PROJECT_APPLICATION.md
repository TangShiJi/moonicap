# MoonICAP 项目申报书

**基本信息**

- 项目名称：MoonICAP——内容适配与扫描网关协议引擎
- 参赛者：唐仕吉
- 联系方式：t1622051617@qq.com / 13384247418
- GitHub 仓库链接：[https://github.com/TangShiJi/moonicap](https://github.com/TangShiJi/moonicap)
- 项目方向：MoonBit 网络协议与内容适配基础库
- 是否为移植项目：否，原创项目

**项目简介**

上传服务和 HTTP 代理接入外部扫描、过滤服务时，需要处理 ICAP 封装偏移、二进制正文、预览及续传。MoonICAP 根据 RFC 3507 实现 MoonBit 原生客户端协议引擎，将编解码、能力协商和事务状态封装为可复用 API。协议核心通过 Bytes 和读写回调连接宿主，可用于原生程序或 Wasm 环境中的文件服务、代理和网关。

**预期使用场景**

1. 文件上传：上传服务用 REQMOD 发送文件预览；收到 100 Continue 后补发剩余正文，再将未修改、适配后内容或服务拒绝结果交给上传策略处理。
2. 代理响应：代理用 RESPMOD 发送源站 HTTP 头和二进制正文；收到适配结果后替换响应，收到 204 则保留原文，服务错误交给代理的错误策略处理。
3. 网关协商：网关启动及能力到期时发送 OPTIONS，读取 Methods、Preview、ISTag、TTL 和 Transfer-*，按文件类型选择预览、完整传输或跳过适配。

**核心功能范围**

- 提供 OPTIONS、REQMOD、RESPMOD 编解码，处理 Encapsulated 偏移、HTTP 头、分块正文、扩展和 trailer。
- 提供 Preview、ieof、100 Continue 和终态管理；续传只发送正文后缀，协议错误和宿主读写错误显式返回。
- 提供能力解析、到期判断、传输策略选择、HTTP hop-by-hop 清理及可配置资源预算。
- 交付客户端协议核心和 CLI；采用有界整报文缓冲，连接、TLS、认证、超时和业务策略由宿主实现。

**预期验收产物**

- Mooncakes 包 `TangShiJi/moonicap@0.1.5`，可通过 `moon add TangShiJi/moonicap@0.1.5` 安装。
- 三个可运行示例，覆盖上传预览续传、代理响应适配和网关能力协商。
- 四目标测试、独立原始报文用例及 c-icap TCP 互操作；验证封装偏移、二进制往返、续传字节、结果状态和非法输入处理。
- README、API 文档、协议兼容说明及覆盖检查、构建和测试的持续集成。

**移植或参考说明**

协议代码依据 [RFC 3507](https://www.rfc-editor.org/rfc/rfc3507.html) 独立实现，采用 Apache-2.0。Copilot 初始化工作流参考 [GitHub Docs 示例](https://docs.github.com/en/copilot/how-tos/use-copilot-agents/coding-agent/customize-the-agent-environment)，采用 MIT 并保留授权通知。c-icap 用作外部互操作测试服务。
