# 九项验收与复现

| 赛事要求 | 交付与核对 |
|---|---|
| MoonBit 为主，moonc ≥ 1.0.0-rc3 | 协议、状态、驱动和能力协商均是根目录 .mbt；Python 只作测试网络宿主 |
| 公开仓库、清晰历史 | https://github.com/TangShiJi/moonicap ；实质功能提交，不拆空提交凑数 |
| 声明功能可运行 | COMPATIBILITY.md 的按条款行为、成功和失败路径 |
| README | 固定版本安装、导入、SDK 示例、CLI、范围、命令 |
| CI | 格式、四目标检查/测试、Release 构建、三个示例、独立 c-icap、包内容审计 |
| 可运行示例 | examples/upload_scan、proxy_response、service_options 均有可失败断言 |
| 完整核心路径测试 | 43 个测试/目标，含半双工交互、资源限制、错误、所有拆分边界、512 随机输入和有效报文变异 |
| Mooncakes 发布 | 发布后用全新模块 moon add 验证，不能仅提供仓库代码或本地引用 |
| 开源许可 | 自有协议代码 Apache-2.0；GitHub 示例工作流 MIT，行内完整通知、LICENSES 原文及 NOTICE 说明；c-icap 仅为外部服务 |

```bash
moon info
moon fmt --check
moon check --target all --deny-warn
moon test --target all --deny-warn
moon run --target native examples/upload_scan
moon run --target native examples/proxy_response
moon run --target native examples/service_options
moon package --list
```

Ubuntu：安装 c-icap 并启动 echo 服务，构建 CLI 后执行 `python scripts/interop_cicap.py --cli <CLI路径>`。CI 保存服务日志和九场景报告。最终发布/安装链接及准确构建来源见 RELEASE_EVIDENCE.md，未完成的步骤不预填“通过”。
