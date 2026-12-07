# MoonICAP 项目申报书

**基本信息**

- 项目名称：MoonICAP——内容适配与扫描网关协议引擎
- 参赛者：唐仕吉；联系方式：t1622051617@qq.com / 13384247418
- GitHub 仓库：[TangShiJi/moonicap](https://github.com/TangShiJi/moonicap)
- 项目方向：新生态项目 / MoonBit 网络协议与安全网关基础库
- 项目性质：原创项目，非移植；协议代码 Apache-2.0，附带工作流 MIT，范围见参考说明

**项目简介与生态价值**

上传服务和 HTTP 代理接入外部扫描、过滤或内容适配服务时，需要处理 ICAP 的封装偏移、预览和续传。仅有 HTTP/TCP 库仍须自行实现这些交互，错误处理不当会混淆协议失败与业务放行。MoonICAP 提供 MoonBit 原生 ICAP/1.0 编解码、服务协商和客户端交互引擎，通过读写回调接入原生或 Wasm 宿主，供文件服务、代理和网关复用。

2026-12-02 检索 Mooncakes 全量 4188 个模块的名称、描述和关键词，未发现 ICAP 同题命中，记录见 `docs/ecosystem-audit.json`。本项目使用独立目录和仓库，与本人此前的分页、CDDL、NATS 项目交付不同协议能力。

**通用性与三个完整场景**

1. **文件上传扫描**：上传服务接收文件，以 REQMOD 发送预览；收到 100 后仅补发剩余正文，结合服务返回的适配结果及扫描产品规则决定后续处理，连接失败单独报错。
2. **代理响应适配**：代理取得源站响应，以 RESPMOD 发送 HTTP 头和二进制正文；收到修改结果后替换响应，收到 204 则保留原文，4xx/5xx 交由代理错误策略处理。
3. **网关能力协商**：网关启动或刷新配置时执行 OPTIONS，读取 Methods、Preview、ISTag、TTL 和 Transfer-*，按文件类型选择预览、完整传输或忽略；能力到期后重新查询。

**核心功能与实现边界**

- 依据 RFC 3507 实现 OPTIONS、REQMOD、RESPMOD，支持 Encapsulated 字节偏移、HTTP 头、二进制分块正文、扩展与 trailer、分片及多消息解码。
- 将报文解析、语义检查与客户端状态分层，处理 Preview、ieof、100 Continue、204、修改结果和服务错误；提供能力到期判断、HTTP hop-by-hop 清理及有读取预算的交互驱动。
- 验收行为：错误偏移、重复关键头、ieof 后 100、未声明的非预览 204 均拒绝；续传仅发送后缀并保留 trailer；宿主读写失败显式返回。
- 交付范围是客户端协议核心。连接、TLS、认证、超时和扫描产品判定由宿主承担；204 仅表示未修改。采用有上限的整报文缓冲，不承诺无限文件流式扫描；厂商 206 扩展不列入本次交付。

**验收产物与复现**

已交付库、CLI、三个可运行示例、四目标各 29 项测试及 CI；与独立 c-icap 0.5.10 完成真实 TCP 九场景互操作。`TangShiJi/moonicap@0.1.2` 已发布至 Mooncakes，全新消费者安装后完成预览、续传与终态断言。可执行 `moon add TangShiJi/moonicap@0.1.2` 安装；具体输入、边界、性能基线和公开验证记录见 `docs/ACCEPTANCE.md`、`docs/RELEASE_EVIDENCE.md`。测试数量作为佐证，不替代行为验收。

**原创、参考与许可**

协议代码根据 [RFC 3507](https://www.rfc-editor.org/rfc/rfc3507.html) 独立实现，采用 Apache-2.0，未移植既有 ICAP 库。Copilot 初始化工作流改编自 GitHub Docs 示例，按 MIT 分发，已在文件头和 `LICENSES/GitHubDocs-MIT.txt` 保留 GitHub 版权及完整许可。[c-icap](https://c-icap.sourceforge.net/) 仅作外部互操作服务，未复制或链接其源码。各部分来源与许可见 NOTICE；兼容修复保留反例、互操作及安装回归。
