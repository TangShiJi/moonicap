# API 与宿主接入

从 `TangShiJi/moonicap` 导入协议 API，完整工程见 [快速入门](QUICKSTART.md)。接口签名见 [pkg.generated.mbti](../pkg.generated.mbti)。

| 入口 | 输入、输出与调用约定 |
|---|---|
| message / Message | 组合起始行、外层头、可选 HTTP 头、Bytes 正文、body_kind 与 trailers；由 encode 或 ClientSession 校验后发送 |
| encode | 校验结构和预算，返回完整 ICAP Bytes |
| decode | 返回 Message 和 consumed；Incomplete 表示字节不足，Malformed 表示语法或结构错误，LimitExceeded 表示超预算；每次解析一条报文 |
| decode_required_headers | 解析报文并检查 Encapsulated 和响应 ISTag 必需头；事务上下文由 ClientSession 校验 |
| new_decoder / Decoder.push | 接收任意分片或连续消息，返回零至多条消息；pending_bytes 表示待解析的字节数 |
| Decoder.finish | 输入结束时调用；残留半条消息返回 Incomplete；失败后创建新解码器 |
| new_session | 接收请求，管理 Preview 和 Allow；正文预算按完整原文计算 |
| ClientSession.start | Ready 状态调用一次，返回首段待发送 Bytes，成功后等待响应 |
| ClientSession.receive | 接收服务端字节片段，返回 Action 数组；宿主按顺序处理动作 |
| ClientSession.finish | 检查事务完成和残留输入；未完成时返回错误 |
| exchange | 同步编排 start/read/write/receive；空 Bytes 表示 EOF，读写 Err 原样返回，max_reads 限制读取次数 |
| capabilities | 解释成功的 OPTIONS；methods 保存支持调用的方法，extension_methods 保存其他扩展方法元数据 |
| Capabilities.expired / transfer_mode | 根据宿主时间和文件扩展名选择刷新与传输策略 |
| prepare_http | 校验 HTTP 起始行和字段，剔除 hop-by-hop 与 Connection 指定字段；forwarded 返回待放入 ICAP 外层的代理认证字段 |
| parse_uri | 解析 ICAP 服务地址、端口及资源路径，语法范围见 [兼容说明](COMPATIBILITY.md) |
| encode_chunks | 生成分块正文，可用于续传；外层报文和事务状态由调用方管理 |

## 状态与动作

Ready → start → PreviewWait 或 FinalWait。预览尚未结束时收到 100，返回 Send(剩余正文的分块编码)，进入 FinalWait。收到合法最终响应后进入 Done；解析、结构或状态错误进入 Broken。Done 和 Broken 状态下应结束本次会话。

| 动作 | 宿主处理 |
|---|---|
| NeedInput | 继续读取连接，并应用宿主超时策略 |
| Send(bytes) | 按顺序完整写出字节；写失败结束事务 |
| Unchanged | 保留原始内容 |
| Adapted(message) | 使用适配后的 HTTP 报文和正文 |
| Rejected(status, reason) | 将服务状态和原因交给应用错误策略 |

## 资源与连接

通过 limits 配置头块、字段数、完整正文和分块大小。默认预算见 [兼容说明](COMPATIBILITY.md)。库保存有界完整报文；TCP/TLS、认证、重试、超时和业务处理由宿主提供。

`exchange` 的 read 回调返回 `Result[Bytes, ProtocolError]`，write 回调返回 `Result[Unit, ProtocolError]`。连接关闭使用空 Bytes 表示，其他 I/O 失败返回 Err；客户端据此结束或推进事务。
