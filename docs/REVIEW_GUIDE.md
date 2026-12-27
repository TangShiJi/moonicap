# 验收入口与评分风险自查

## 已知规则与推测必须分开

官方公开页强调真实需求、可运行可测试可维护、MoonBit 为主、公开历史、开源许可和选手理解。用户提供的12月通知另要求 rc3、CI、可运行示例、核心测试和 Mooncakes 公开安装。公开页没有给出以下权重或“70分”的计算方法：[赛事页面](https://moonbitlang.github.io/Hackathon2026/)。

根据以前被退回的实际理由，最合理的工作假设是先检查硬门槛，再测试声明功能，最后评价质量与价值。公开包缺失、许可缺失、核心行为明显误判可能直接导致不通过，不能靠加页面、加测试数抵消。

以下是内部优化模型，不是官方评分表，也不用于宣称本项目已经得了某个分数：

| 推测维度 | 内部权重 | 实际可核对内容 |
|---|---:|---|
| 核心正确性与标准边界 | 35 | 合法/非法成对输入、方法对应布局、Preview 状态、预算、必需头检查 |
| 功能闭环与实际需求 | 25 | OPTIONS → REQMOD/RESPMOD → 预览/续传 → 终态，真实独立服务互通 |
| 测试和复现可信度 | 15 | 独立 wire 语料、真实 TCP、公开消费者、三操作系统，保留失败基线 |
| 使用体验与文档 | 10 | 新目录公开安装、完整主程序、API 合同、CLI 错误码与指南 |
| 工程质量与维护 | 10 | 模块分层、明确错误、资源上限、版本变更、可追溯提交 |
| 生态价值与开源来源 | 5 | ICAP 特有封装与半双工能力，明确宿主责任，完整许可证通知 |

## 先看这四个入口

1. [公开安装完整教程](QUICKSTART.md)：复制两个文件即可执行完整事务断言。模拟输入与真实网络验证分开说明。
2. [API 接入约定](API_GUIDE.md)：连接、TLS、认证、重试和时间限制由宿主提供；失败不得默认为扫描通过。
3. [标准复核](STANDARD_REVIEW.md)：保留过去误拒/误放记录；decode 不知道请求方法，ClientSession 才校验事务。新 API decode_required_headers 额外核对 Encapsulated、响应 ISTag 两个必需头，不冒充完整 RFC 认证器。
4. [发布证据](RELEASE_EVIDENCE.md)：公开注册中心构建状态、仓库外消费者和独立服务原始报告。

## 本轮补强

- `decode_required_headers`：给需要检查 RFC 4.4.1/4.7 必需头的调用方明确入口，原 decode 保留互操作宽容。
- CLI `transaction METHOD URI BODY_BASE64 PREVIEW_OR_MINUS RECEIVED_BASE64`：用累计收到的字节重放一个有界小事务，输出 initial/send/result/body，连接和协议状态分工明确。它是验证适配器，不是生产大文件流式客户端。
- `scripts/interop_session.py`：Python 只执行 socket 读写和进程调用；实际首段、续传、状态转移和终态由 MoonBit ClientSession 处理。八个网络场景覆盖两种方法、无预览/零预览/部分/完整预览及二进制数据；旧九场景 codec 互操作继续保留。
- `scripts/check_cli.py`：17 项黑盒检查，覆盖参数错误、坏 URI、必需头模式、早期 204、禁止的 204、正常修改、重复 100、ieof 后 100；不把进程崩溃当正常拒绝。
- IPv6 URI 括号内不再接受随意字符串、非法多重压缩或越界 IPv4 尾部。

## 一键复现

GitHub Actions 的 CI 可通过 workflow_dispatch 执行全部验证。Linux 任务运行独立 c-icap，macOS/Windows 运行 SDK、CLI、四目标 debug/release 测试和示例。公开消费者是单独的 workflow_dispatch，不检出协议源码，安装固定发布版本运行。

本地按 README 的工具链配置执行：

```sh
moon check --target all --deny-warn
moon test --target all --deny-warn
moon test --target all --release --deny-warn
moon build --target native --release cmd/main
python scripts/check_cli.py --cli _build/native/release/build/cmd/main/main.exe
python scripts/check_wire_corpus.py --cli _build/native/release/build/cmd/main/main.exe
```

旧九场景与新增八场景测试都使用外部 c-icap echo，不证明任何杀毒厂商已认证或文件安全。新增工作的结果只在工作流实际成功后写入发布记录。月度验收、季度优秀项目及满分评价不是同一概念；该内部模型不能保证其中任何结果。
