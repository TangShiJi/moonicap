# MoonICAP

MoonBit 原生 ICAP/1.0 协议编解码、OPTIONS 协商与 Preview 客户端交互引擎。面向上传扫描、HTTP 请求过滤和响应内容适配；接入符合 RFC 3507 的适配服务。它不提供杀毒引擎，也不会将服务器返回 204 直接解释为“文件安全”。

核心库与传输分离：调用方负责 TCP/TLS、超时与重连，库负责字节边界、封装偏移、chunked body、Preview/100/204 状态和错误。通过 bytes API 可接入 MoonBit 原生服务器或 Wasm 宿主。

## 范围

- OPTIONS、REQMOD、RESPMOD 请求/响应，绝对 ICAP URI 与 IPv6 authority。
- Encapsulated 偏移、HTTP 请求/响应头、null/req/res/opt body、二进制正文、chunk extensions 与 trailers。
- Preview: 0、提前结束 ieof、100 Continue 后仅发送未发送后缀、早期 204、适配结果与服务错误。
- OPTIONS Methods/ISTag/Preview/TTL/Transfer-*、能力到期与传输策略选择。
- 大小和数量限制、分片输入与多报文解码、错误后状态失效；HTTP hop-by-hop 清理。

标准基准：[RFC 3507](https://www.rfc-editor.org/rfc/rfc3507.html)。第三方扩展 ICAP 206 不作为 RFC 3507 能力承诺。网络、TLS、身份认证策略、杀毒判定及流式磁盘存储由宿主处理。解码器为有上限的整报文缓冲，不宣称恒定内存或无限文件吞吐。完整兼容边界和已验证范围将随验收记录列明。

## 开发与复现

```bash
moon info
moon fmt --check
moon check --target all --deny-warn
moon test --target all --deny-warn
moon build --target native --release cmd/main
moon run --target native cmd/main -- options icap://localhost:1344/echo
```

CLI 使用 Base64 输入输出保留二进制字节，decode 返回状态、正文 Base64 和消费字节数；输入不足退出 3，非法报文退出 2。Python 验证宿主仅用于本地网络互操作，不进入核心运行依赖。

公开发布及独立安装验证完成后，会记录准确版本、Mooncakes 状态与消费者结果；开发中不能将未发布版本描述为可安装。

## 原创与许可

原创 MoonBit 实现，依据 RFC 3507 独立设计，没有移植其他实现。代码 Apache-2.0。c-icap 仅作独立互操作测试服务，不复制或链接其源代码。生态查重见 docs/ecosystem-audit.json；2026-12-02 检索 4188 个模块的名称、描述、关键词，未发现 ICAP 同题命中，结论限定于公开元数据检索。
