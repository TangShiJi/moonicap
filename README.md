# MoonICAP

[![CI](https://github.com/TangShiJi/moonicap/actions/workflows/ci.yml/badge.svg)](https://github.com/TangShiJi/moonicap/actions/workflows/ci.yml)

MoonICAP 是 MoonBit 原生的 ICAP/1.0 客户端协议库，面向文件上传扫描、HTTP 请求过滤和响应内容适配。提供报文编解码、OPTIONS 能力协商、Preview 预览与续传，通过读写回调接入 TCP/TLS 或 Wasm 宿主。

## 安装

需要 `moonc >= 1.0.0-rc3`，安装工具链见 [MoonBit 下载页](https://www.moonbitlang.com/download/)。

```sh
moon add TangShiJi/moonicap@0.1.5
```

在使用方的 `moon.pkg` 中添加：

```moonbit
import { "TangShiJi/moonicap" @icap }
```

完整可运行工程见 [快速入门](docs/QUICKSTART.md)。

## 使用

以下片段使用预设响应演示文件内容预览与续传，可放入快速入门的 `fn main raise` 中执行：

```moonbit
let request = @icap.message(
  Request(Reqmod, "icap://scanner.example/scan"),
  headers=[("Host", "scanner.example")],
  body_kind=RequestBody,
  body=b"abcdef",
)
let responses = [
  b"ICAP/1.0 100 Continue\r\n\r\n",
  b"ICAP/1.0 204 No Content\r\nISTag: \"v1\"\r\n\r\n",
]
let sent : Array[Bytes] = []
let outcome = @icap.exchange(
  request,
  () => Ok(responses.remove(0)),
  wire => { sent.push(wire); Ok(()) },
  preview=Some(3),
).unwrap()
assert_eq(outcome, Unchanged)
assert_eq(sent.length(), 2)
assert_eq(sent[1], b"3\r\ndef\r\n0\r\n\r\n")
```

接入服务时，宿主建立连接，将读取到的 `Bytes` 交给读回调，并在写回调中发送全部字节。`exchange` 返回 `Unchanged`、`Adapted` 或 `Rejected`，读写失败通过 `Result` 返回。需要异步调度时，可用 `ClientSession.start/receive/finish` 驱动交互。

## 功能

- OPTIONS、REQMOD、RESPMOD 报文，ICAP URI 与 IPv6 地址解析。
- Encapsulated 字节偏移、HTTP 请求与响应头、二进制分块正文、chunk extensions 和 trailers。
- Preview、ieof、100 Continue、204 及适配结果处理；续传只发送剩余正文。
- OPTIONS 的 Methods、ISTag、Preview、TTL、Transfer-* 解析，以及能力到期判断和传输策略选择。
- 分片和连续报文解码、可配置资源预算、HTTP hop-by-hop 字段清理。

协议基准为 [RFC 3507](https://www.rfc-editor.org/rfc/rfc3507.html)。核心库管理协议字节和事务状态；宿主管理连接、TLS、认证、超时及业务策略。默认正文预算为 16 MiB，使用有界整报文缓冲。具体方法、解码模式与扩展支持见 [兼容范围](docs/COMPATIBILITY.md)。

## 示例与 CLI

```sh
moon run --target native examples/upload_scan
moon run --target native examples/proxy_response
moon run --target native examples/service_options
moon run --target native cmd/main -- options icap://localhost:1344/echo
```

CLI 提供 `options`、`request`、`preview`、`chunks`、`decode`、`decode-required` 和 `transaction` 命令，二进制参数使用 Base64。解码输入不足退出 3，非法输入退出 2。`transaction` 输出客户端发送动作和事务结果，便于测试宿主连接。

## 开发

```sh
moon info
moon fmt --check
moon check --target all --deny-warn
moon test --target all --deny-warn
moon test --target all --release --deny-warn
moon build --target native --release cmd/main
```

CI 覆盖 Linux、macOS、Windows，执行检查、构建、四目标测试、示例、CLI 校验和独立 c-icap TCP 互操作。独立消费者工作流从 Mooncakes 安装公开包并执行示例与标准用例。

- [API 与宿主接入](docs/API_GUIDE.md)
- [测试说明](docs/TESTING.md)
- [性能测量](docs/BENCHMARKS.md)
- [贡献指南](CONTRIBUTING.md)
- [安全说明](SECURITY.md)
- [项目申报书](docs/PROJECT_APPLICATION.md)

## 许可证

协议代码采用 [Apache-2.0](LICENSE)。Copilot 初始化工作流改编自 GitHub Docs 示例，采用 [MIT](LICENSES/GitHubDocs-MIT.txt)，文件头保留版权和授权通知。来源及许可范围见 [NOTICE](NOTICE)。
