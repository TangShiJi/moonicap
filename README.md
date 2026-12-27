# MoonICAP

验收复现入口：[检查步骤、扣分风险与本轮补强](docs/REVIEW_GUIDE.md)。评分权重仅为内部推测，具体工作以可运行行为和实际发布记录为准。

Latest review: [RFC 3507 compatibility and public installation](docs/STANDARD_REVIEW.md). 45 independent wire cases; historical failures and fixes are retained in the evidence reports.

[![CI](https://github.com/TangShiJi/moonicap/actions/workflows/ci.yml/badge.svg)](https://github.com/TangShiJi/moonicap/actions/workflows/ci.yml)

主办方参照项目的工程对照、差距和补齐结果见 [abc2midi 对照自查](docs/REFERENCE_COMPARISON.md)。CI 覆盖 Linux、macOS、Windows 宿主；四编译目标与宿主操作系统分开核对。

## 工具链要求

需要 `moonc >= 1.0.0-rc3`；本轮使用 `moonc v1.0.0-rc3+59b6157b9` 验证。先执行 `moon version --all` 和 `python scripts/check_toolchain.py`。官方安装方式见 [下载页](https://www.moonbitlang.com/download/)，旧编译器须先升级。CI 与发布流程会拒绝低于下限的编译器。

## 安装与最小使用

```bash
moon add TangShiJi/moonicap@0.1.5
```

在使用方 moon.pkg 中导入 `"TangShiJi/moonicap" @icap`：

```moonbit
let request = @icap.message(
  Request(Reqmod,"icap://scanner.example/scan"),
  headers=[("Host","scanner.example")],
  body_kind=RequestBody,
  body=b"file-content",
)
let client = @icap.new_session(request,preview=Some(4)).unwrap()
let first = client.start().unwrap()
// 宿主写出 first，并将服务端读取的 Bytes 传入 receive。
let actions = client.receive(b"ICAP/1.0 100 Continue\r\n\r\n").unwrap()
// actions 中的 Send(bytes) 必须由宿主写出；Unchanged/Adapted/Rejected 为终态。
```

也可使用 `exchange(request, read, write, preview=Some(4))`，由读写回调接入宿主连接并执行完整交互。超时/读写错误通过 Result 传播；不得默认为扫描通过。

调用顺序、状态和错误处理约定见 [API 接入说明](docs/API_GUIDE.md)。

MoonBit 原生 ICAP/1.0 协议编解码、OPTIONS 协商与 Preview 客户端交互引擎。面向上传扫描、HTTP 请求过滤和响应内容适配；接入符合 RFC 3507 的适配服务。它不提供杀毒引擎，也不会将服务器返回 204 直接解释为“文件安全”。

核心库与传输分离：调用方负责 TCP/TLS、超时与重连，库负责字节边界、封装偏移、chunked body、Preview/100/204 状态和错误。通过 bytes API 可接入 MoonBit 原生服务器或 Wasm 宿主。

0.1.4: [RFC 3507 standards review and compatibility boundaries](docs/STANDARD_REVIEW.md).

## 范围

- OPTIONS、REQMOD、RESPMOD 请求/响应，绝对 ICAP URI 与 IPv6 authority。
- Encapsulated 偏移、HTTP 请求/响应头、null/req/res/opt body、二进制正文、chunk extensions 与 trailers。
- Preview: 0、提前结束 ieof、100 Continue 后仅发送未发送后缀、早期 204、适配结果与服务错误。
- OPTIONS Methods/ISTag/Preview/TTL/Transfer-*、能力到期与传输策略选择。
- 大小和数量限制、分片输入与多报文解码、错误后状态失效；HTTP hop-by-hop 清理。

标准基准：[RFC 3507](https://www.rfc-editor.org/rfc/rfc3507.html)。第三方扩展 ICAP 206 不作为 RFC 3507 能力承诺。网络、TLS、身份认证策略、杀毒判定及流式磁盘存储由宿主处理。解码器为有上限的整报文缓冲，不宣称恒定内存或无限文件吞吐。完整兼容边界和已验证范围将随验收记录列明。

0.1.3 修复：完整正文预算在 Preview 截断前检查；100 Continue 后的续传也遵守配置的分块上限。详见 [12月截止前核查](docs/DECEMBER_FINAL_REVIEW.md)。

## 开发与复现

希望直接体验公开包，可先运行 [新建消费者的完整教程](docs/QUICKSTART.md)，无需克隆本仓库。教程中的响应是显式模拟输入；独立 c-icap 网络验证另在 CI 执行。

```bash
moon info
moon fmt --check
moon check --target all --deny-warn
moon test --target all --deny-warn
moon test --target all --release --deny-warn
moon build --target native --release cmd/main
moon run --target native cmd/main -- options icap://localhost:1344/echo
```

CLI 使用 Base64 输入输出保留二进制字节，decode 返回状态、正文 Base64 和消费字节数；输入不足退出 3，非法报文退出 2。Python 验证宿主仅用于本地网络互操作，不进入核心运行依赖。

`decode-required` 额外检查 RFC 3507 的 Encapsulated 和响应 ISTag 必需头；不代替方法相关事务校验。`transaction` 可向 socket 宿主输出 ClientSession 的实际发送动作和终态；CI 另用八个真实 TCP 场景验证此路径，原九个编解码互操作场景继续保留。

```bash
moon run --target native examples/upload_scan
moon run --target native examples/proxy_response
moon run --target native examples/service_options
```

43 个测试在四目标分别执行；另有 512 个确定性畸形输入、有效报文单字节变异、全部拆分位置及 c-icap 真实互操作。独立服务安装、日志和九场景报告见 CI 产物。测试数量不代替行为验收。

[兼容与资源边界](docs/COMPATIBILITY.md)、[九项验收](docs/ACCEPTANCE.md)、[性能基线](docs/BENCHMARKS.md)、[发布证据](https://github.com/TangShiJi/moonicap/blob/main/docs/RELEASE_EVIDENCE.md)。安装成功必须由公开包和不检出源码的消费者共同验证。

## 原创与许可

协议代码为原创 MoonBit 实现，依据 RFC 3507 独立设计，采用 Apache-2.0。`.github/workflows/copilot-setup-steps.yml` 改编自 GitHub Docs 示例并保留说明性注释，该文件采用 MIT，文件头携带完整 GitHub 版权、授权及免责声明，原文另见 [LICENSES/GitHubDocs-MIT.txt](LICENSES/GitHubDocs-MIT.txt)，适用范围见 [NOTICE](NOTICE)。c-icap 仅作独立互操作测试服务，不复制或链接其源代码。生态查重见 docs/ecosystem-audit.json；2026-12-02 检索 4188 个模块的名称、描述、关键词，未发现 ICAP 同题命中，结论限定于公开元数据检索。

0.1.x 接收兼容修复，修改必须保留协议反例与独立服务验证；性能优化先保留语义，再比较同一基准。见 CONTRIBUTING.md、SECURITY.md 和 NOTICE。此项目使用独立目录和仓库，与本人的分页、CDDL、NATS 或韧性库方向不同。
