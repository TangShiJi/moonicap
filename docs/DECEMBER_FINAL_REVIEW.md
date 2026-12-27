# 12月最终验收核查（2026-12-27）

本轮按选手收到的最终指南核查：验收采用 2026-12-31 23:59 的仓库快照，2027 年 1 月第一周验收，无需再次提交表格。本记录是工程自查，不代表赛事评分。

## 工具链及复现

最低 `moonc 1.0.0-rc3`。本地使用官方分发的 `moonc v1.0.0-rc3+59b6157b9 (2026-12-22)`、`moon 0.1.20261218`。工具链安装在工作区临时目录，未替换机器上其他项目使用的旧工具链。CI 与发布前运行 `scripts/check_toolchain.py`，并用边界测试防止把 rc2、beta 或无法识别的版本判为合格。

```sh
python scripts/test_toolchain.py
python scripts/check_toolchain.py
python scripts/check_license_notices.py
moon info
moon fmt --check
moon check --target all --deny-warn
moon test --target all --deny-warn
moon test --target all --release --deny-warn
moon build --target native --release cmd/main
moon run --target native examples/upload_scan
moon run --target native examples/proxy_response
moon run --target native examples/service_options
```

独立报文验证：`python scripts/check_wire_corpus.py --cli <编译后的CLI路径>`。Linux CI 另安装 c-icap echo 服务并运行 `scripts/interop_cicap.py`，保存真实 TCP 交互报告，不将模拟响应示例冒充外部网络验证。

## 本轮实际修复

先新增测试，再在修复前运行：32 项中 2 项失败，分别复现以下边界问题；修复后四目标各 32 项通过，release 模式同样通过。

1. 原正文为 6 字节、`max_body=5`、Preview 为 0 或 2 时，旧实现会只核对预览片段。现在创建会话即拒绝整个超限正文；恰好 6 字节预算仍可接受。
2. 剩余 `bcdef`、`max_chunk=2` 时，旧实现一次发出 5 字节续传块。现在发出 2、2、1 字节三个块，遵守同一会话的配置。
3. 另验证续传阶段的宿主写失败：显式返回原错误，不继续读取、不返回 `Unchanged`。

原有 36 条独立 wire 语料、Preview/ieof/204 反例、OPTIONS 协商及 MIT 通知检查继续保留。未新增扫描引擎、网络连接池或厂商 206 的交付承诺。

## 九项交付对应

| 要求 | 可直接检查的交付 |
|---|---|
| MoonBit 为主、编译器下限 | 协议核心根目录 `.mbt`，CI 实测版本门禁 |
| 仓库公开、历史清楚 | 原仓库 main 持续提交，保留历史失败记录 |
| 声明核心功能 | COMPATIBILITY.md 对应输入、输出、错误和资源边界 |
| README 可复现 | 固定版本安装、包导入、CLI、示例、工具链要求 |
| CI 检查/构建/测试 | 格式、四目标 check、debug/release test、native CLI 构建 |
| 运行示例 | 上传预览、代理响应、服务协商三个可执行示例 |
| 核心路径测试 | 32 项/目标、36 条独立原始报文及 c-icap TCP 场景 |
| Mooncakes 发布及安装 | 0.1.3；准确发布、安装状态和工作流链接见 RELEASE_EVIDENCE.md |
| OSI 许可与来源 | 自有协议 Apache-2.0；GitHub 示例工作流 MIT 全文、版权及 NOTICE |

## 对照主办方参照项目

阅读 [Milky2018/abc2midi](https://github.com/Milky2018/abc2midi) 的公开目录、README 与 `stable_check.yml`，对照可安装库、CLI、示例、独立测试和四目标 debug/release CI 的交付方式；未复制其源码或音乐素材。该参照另有浏览器工作室，MoonICAP 则交付协议库及宿主回调，不以跨领域的功能数量估算分数。本轮补齐 release 测试和工具链门禁，以可复现行为核对完成度。

发布包、源码快照及消费者安装证据统一追加至 [RELEASE_EVIDENCE.md](RELEASE_EVIDENCE.md)，未确认的远程结果不预填成功。
