# API 与宿主接入约定

先运行 [完整安装教程](QUICKSTART.md)。所有协议 API 从 `TangShiJi/moonicap` 导入；无 TCP/TLS 运行时依赖。接口签名以根目录 pkg.generated.mbti 为准，以下说明解释调用顺序和责任。

| 入口 | 输入、输出与约束 |
|---|---|
| message / Message | 组合起始行、外层头、可选 HTTP 头、Bytes 正文、body_kind 与 trailers；构造不是验证，发送须经 encode 或 ClientSession |
| encode | 检查结构与预算，返回完整 ICAP Bytes；HTTP 部分必须符合 Encapsulated 对应布局，不自动修复无效请求 |
| decode | 返回 Message 和 consumed；Incomplete 表示当前字节不足，Malformed 表示语法/结构错误，LimitExceeded 表示超预算。成功只消耗一条报文 |
| decode_required_headers | 在 decode 上额外要求 Encapsulated、响应 ISTag；不证明所有 RFC 条款或当前方法的事务语义 |
| new_decoder / Decoder.push | 处理任意分片和拼接，返回零至多条消息；pending_bytes 是尚未构成消息的原始字节数 |
| Decoder.finish | 输入真正结束后调用；有残留半条消息返回 Incomplete，失败后的解码器需重建 |
| new_session | 仅接受请求；库管理 Preview/Allow，调用方不得再手工塞 Preview 或 ieof。正文预算约束整个原文 |
| ClientSession.start | Ready 状态调用一次，返回首段待发送 Bytes。成功后等待响应，失败后状态 Broken |
| ClientSession.receive | 接收服务端任意字节片段，返回 Action 数组；按顺序处理每个 Send。终态后不得继续 receive |
| ClientSession.finish | 检查事务是否真正完成且没有半条报文；EOF 或读取预算耗尽不能当成成功 |
| exchange | 同步编排 start/read/write/receive；read 返回空 Bytes 为 EOF，读写 Err 原样传播。max_reads 限制读取次数，不等于超时 |
| capabilities | 解释成功 OPTIONS；methods 仅含已实现的方法，extension_methods 仅保留扩展元数据，不代表能够发起调用 |
| Capabilities.expired / transfer_mode | 根据宿主提供的时间与文件扩展名选择刷新和传输策略；缓存存储由宿主拥有 |
| prepare_http | 校验 HTTP 起始行和字段，剔除 hop-by-hop 及 Connection 指定字段；代理认证头通过 forwarded 返回，供宿主置于 ICAP 外层 |
| parse_uri | 解析 ICAP 服务地址、默认端口及资源路径；不执行 DNS、连接或认证，userinfo 等限制见 STANDARD_REVIEW.md |
| encode_chunks | 仅输出分块正文，不含 ICAP 首行/头部；可用于续传，不能代替完整事务的状态校验 |

## 事务状态与结果

Ready → start → PreviewWait 或 FinalWait。未结束预览收到 100 后返回 Send(剩余正文的分块编码)，状态进入 FinalWait；收到合法最终响应后进入 Done。解析、结构或状态错误会进入 Broken，需要重新创建会话。

宿主处理 Action：

- NeedInput：继续读取；实际超时和连接关闭由宿主显式报错。
- Send(bytes)：按字节原样写出全部内容；写失败立即终止。
- Unchanged：204 表示未修改原文，不是查毒安全证明。
- Adapted(message)：使用适配后报文，区分其 HTTP 状态与外层 ICAP 状态。
- Rejected(status, reason)：服务返回非成功终态，交给宿主错误策略处理；不得静默转成扫描通过。

默认 max_head=64 KiB、max_headers=128、max_body=16 MiB、max_chunk=1 MiB；可用 limits 配置。max_body 不会因 Preview 较小而放宽。库保存有界完整报文，不能把它宣传为恒定内存的大文件流式 SDK。连接重用、TLS 校验、认证、重试、超时和业务放行策略均由宿主实现。

## 复现证据

完整教程在独立模块从 Mooncakes 安装 0.1.4 后实测；仓库外消费者另运行八组标准回归。库内测试和原始 wire/c-icap 报告见 [发布记录](RELEASE_EVIDENCE.md)。[标准复核](STANDARD_REVIEW.md) 区分通用编解码、方法上下文校验、互操作宽容和未实现能力；没有将 decode 成功当作严格 RFC 认证。
