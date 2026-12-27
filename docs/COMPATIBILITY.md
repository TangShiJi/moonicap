# 协议兼容范围

MoonICAP 根据 [RFC 3507](https://www.rfc-editor.org/rfc/rfc3507.html) 实现 ICAP/1.0 客户端协议核心，提供报文编解码和客户端事务管理。

## 方法与事务

| 能力 | 行为 |
|---|---|
| 请求与响应 | 支持 OPTIONS、REQMOD、RESPMOD；头名大小写不敏感，支持折行；重复的 framing、Host、Preview、ISTag 字段返回错误 |
| 封装布局 | 按字节解析 req/res HTTP 头；偏移从 0 递增，校验段顺序和正文数量；null-body 对应空正文 |
| 分块正文 | 支持二进制、十六进制长度、带引号扩展、终止块与 trailer；校验长度、CRLF 及 framing trailer |
| Preview | 支持 0 字节预览和 ieof；收到 100 后只发送剩余正文并保留 trailer；ieof 后收到 100 返回错误 |
| 204 | 预览阶段接受 204；非预览事务需声明 Allow:204；Unchanged 表示保留原文 |
| 适配结果 | REQMOD 接受修改后的请求或用于满足请求的 HTTP 错误响应；RESPMOD 接受响应结构；适配事务拒绝 opt-body |
| 服务错误 | 4xx/5xx 作为 Rejected 返回；成功终态核对 ISTag |
| OPTIONS | 解析 Methods、ISTag、Preview、TTL、Max-Connections 和 Transfer-*；合并重复列表字段，按扩展名选择传输策略 |
| 扩展方法 | 通过 extension_methods 保留服务声明的扩展方法名称；发起调用支持 OPTIONS、REQMOD、RESPMOD |
| HTTP 适配 | prepare_http 校验起始行与字段，移除 hop-by-hop 及 Connection 指定字段，将代理认证字段交给宿主转发 |
| 生命周期 | 支持分片和连续消息；检测 EOF 截断、终态后残留报文和非法状态转换；读写错误通过 Result 返回 |

ISTag 使用 quoted-string 语法，支持空值，解码内容上限为 32 字节。URI 支持大小写不敏感的 ICAP scheme、IPv6 数值地址和默认端口 1344，空端口使用默认值；解析器拒绝 userinfo、错误转义和越界端口。

## 解码与事务校验

- `decode` 解析单条报文，返回消息和 consumed，便于调用方继续处理后续字节。为适配服务实现，允许 OPTIONS 请求以及 100、204、错误响应省略 Encapsulated。
- `decode_required_headers` 在报文解析后要求 Encapsulated 和响应 ISTag，检查 RFC 3507 的这两项必需头。
- `ClientSession` 和 `exchange` 根据请求方法、预览状态及 Allow 声明检查响应布局与状态转换。100 和错误响应允许缺少 ISTag，成功终态要求合法 ISTag。

## 字节表示与资源预算

正文使用 `Bytes`。ICAP/HTTP 头值按 ISO-8859-1 单字节映射保留 octet；大于 U+00FF 的直接头值返回错误。URI 非 ASCII 字符使用百分号编码。

| 预算 | 默认值 |
|---|---|
| 头块及单行 | 64 KiB |
| 头字段数 | 128 |
| 完整正文 | 16 MiB |
| 单块正文 | 1 MiB |
| exchange 读取次数 | 4096 |

预算可配置。max_body 约束预览前的完整正文；预览和续传均遵守 max_chunk。Decoder 使用有界整报文缓冲，分片推进时会重新解析已有输入。

## 宿主集成

宿主提供 TCP/TLS、DNS、身份认证、超时、连接池、重试、能力缓存及扫描产品业务策略。扫描结果含义按所接入产品的约定处理，204 的协议含义是内容未修改。磁盘流式正文和厂商 206 扩展属于后续扩展范围。

可运行示例见 [快速入门](QUICKSTART.md)，测试命令及 c-icap 集成见 [测试说明](TESTING.md)。
