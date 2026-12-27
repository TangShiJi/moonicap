# 协议范围与可直接验收的行为

0.1.2 补充：[最终验收双向检查](FINAL_ACCEPTANCE.md)。重复的 Methods 等列表字段合并后解释；ISTag 按 quoted-string 检查并限制解码内容不超过 32 字节，允许合法空值。终态后仍有残留半条报文时拒绝返回完成结果。HTTP 起始行和原始头部控制字符分别核对，不靠宽泛空白归一化隐藏错误。

基准：RFC 3507 ICAP/1.0。交付角色是传输无关的客户端协议核与消息编解码器，不是杀毒产品、HTTP 代理服务器或自行建立连接的网络 SDK。HTTP 库无法替代 ICAP 的 Encapsulated 字节偏移和 Preview 半双工状态；本库可由 TCP/TLS/Wasm 宿主复用。

| 条款/能力 | 实现与验收行为 |
|---|---|
| 4.1–4.3 请求/响应 | OPTIONS/REQMOD/RESPMOD、版本/状态行、大小写不敏感的头名、折行；重复 framing/Host/Preview/ISTag 拒绝 |
| 4.4 封装 | req/res HTTP 头按字节边界解析；偏移从 0 递增、顺序合法、正文最多一个；null-body 不携数据 |
| 4.4 分块 | 二进制正文、十六进制长度、含引号和分号的扩展、终止块/trailer；错误长度和 CRLF 拒绝 |
| 4.5 Preview | 0 字节预览、ieof 提前结束、100 后只发未发送后缀、ieof 后禁止 100、续传保留 trailer |
| 4.6 / 4.7 | Preview 期间可返回 204；非 Preview 未声明 Allow:204 时拒绝 204；成功响应核对 ISTag |
| 4.8 / 4.9 | REQMOD 可返回修改后请求或响应；RESPMOD 拒绝返回请求结构；服务 4xx/5xx 返回显式 Rejected |
| 4.10 OPTIONS | Methods、ISTag、Preview、TTL、Max-Connections、Transfer-* 与唯一默认通配；支持实际服务器的多方法列表 |
| HTTP 适配 | 移除 hop-by-hop 和 Connection 指定字段；代理凭据移至外层；防头部注入 |
| 生命周期 | 分片/拼接消息、EOF 截断、失败后状态失效、宿主读写失败透传、接收次数预算 |

## 表示与预算

正文是 Bytes，不按文本处理。ICAP/HTTP 头的值使用一字节 ISO-8859-1 映射保留原始 octet；大于 U+00FF 的直接头值拒绝，应用需要按相应 HTTP 字段规则编码，不进行静默截断。URI 中非 ASCII 字符需百分号编码。主机/端口解析不负责 DNS 或连接安全策略。

默认头块/单行 64 KiB、128 个字段、正文 16 MiB、单块 1 MiB；可配置。Decoder 是有上限的整报文缓冲，分片推进可能重新解析已有输入，不承诺恒定内存、无限大文件或最佳渐进复杂度。exchange 默认最多 4096 次读取；实际时间限制由宿主提供，错误不能被当作允许上传。调用方须依据配置采用阻断或显式人工处置策略。

普通 204 只表示内容未修改，不是病毒扫描报告。扫描引擎、认证、TLS、超时、连接池、重连、OPTIONS 缓存存储与策略、磁盘流式正文均由宿主提供。第三方 206、厂商专用扫描结果头不列入 RFC 3507 核心能力。没有对所有服务或所有输入作形式化一致性证明。

## 独立验证边界

CI 使用发行版 c-icap 0.5.10 的 echo 服务和真实 TCP 连接；Python 仅担当 socket/进程宿主，报文、chunk continuation 和响应解释由 MoonBit CLI 执行。9 例包括所有字节值、NUL、0xFF、CRLF 的二进制往返。它证明与该独立服务的这些场景互通，不能替代与所有杀毒厂商的认证集成。三个 MoonBit 示例及客户端状态机单元测试另行验证公开 SDK。

参考规范：https://www.rfc-editor.org/rfc/rfc3507.html 。c-icap 作为外部进程测试服务，不复制或链接其实现；以其上游和系统包版权说明为准。

## 0.1.3 资源边界补充

`max_body` 约束整个上传正文，不能通过较小 Preview 绕过；恰好达到上限可接受，超出在创建会话时拒绝。续传单块上限取 `min(8192, max_chunk)`，例如剩余 `bcdef`、上限 2 时发出长度 2、2、1 的三个块。宿主续传写失败立即返回错误，不继续读响应或返回放行。

## 0.1.4

[RFC 3507 review, URI restrictions, extension methods, tolerant framing, and contextual validation](STANDARD_REVIEW.md). `Capabilities.extension_methods` retains unsupported method names without promising their execution.
