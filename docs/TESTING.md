# 测试与开发

## 环境

使用 `moonc >= 1.0.0-rc3`。Python 3 用于工具链检查、CLI 测试和 TCP 互操作宿主。

```sh
moon version --all
python scripts/check_toolchain.py
python scripts/check_license_notices.py
moon info
moon fmt --check
moon check --target all --deny-warn
moon test --target all --deny-warn
moon test --target all --release --deny-warn
moon build --target native --release cmd/main
```

## 核心路径

测试覆盖封装偏移、HTTP 头、二进制分块、预览与续传、服务能力、错误状态和资源预算，并检查分片边界、多消息输入、确定性随机输入及报文变异。各用例在 wasm、wasm-gc、js、native 目标执行。

独立原始报文用例位于 [fixtures/wire-acceptance.json](../fixtures/wire-acceptance.json)。构建 CLI 后执行：

```sh
python scripts/check_wire_corpus.py --cli <CLI路径>
python scripts/check_cli.py --cli <CLI路径>
```

这两组测试核对合法与非法输入的退出码、解码字段、正文和消费字节数，以及命令参数处理。

## 可运行示例

```sh
moon run --target native examples/upload_scan
moon run --target native examples/proxy_response
moon run --target native examples/service_options
```

三个示例分别检查预览续传、HTTP 响应适配、服务能力到期和传输策略。独立使用方可按 [快速入门](QUICKSTART.md) 安装公开包并运行完整主程序。

## c-icap 互操作

在 Ubuntu 安装 c-icap 并启用 echo 服务，默认监听 `127.0.0.1:1344`。服务配置与启动命令见 [CI 工作流](../.github/workflows/ci.yml)。构建 CLI 后执行：

```sh
python scripts/interop_cicap.py --cli <CLI路径>
python scripts/interop_session.py --cli <CLI路径>
```

第一组检查 OPTIONS、REQMOD、RESPMOD 的报文往返；第二组通过真实 TCP 响应驱动 ClientSession，检查预览、完整正文、续传和终态。Python 提供 socket 和进程宿主，报文处理与状态转换由 MoonBit CLI 执行。

## 持续集成

- [CI](https://github.com/TangShiJi/moonicap/actions/workflows/ci.yml)：Linux、macOS、Windows 检查、构建、四目标 debug/release 测试及示例；Linux 执行 c-icap 互操作并保存测试报告。
- [公开包安装](https://github.com/TangShiJi/moonicap/actions/workflows/consumer-install.yml)：在独立工程从 Mooncakes 安装固定版本，执行主程序和标准行为测试。
- [发布](https://github.com/TangShiJi/moonicap/actions/workflows/publish.yml)：检查工具链、许可证、格式、构建和测试，然后发布模块。
