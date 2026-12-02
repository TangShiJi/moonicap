# 0.1.0 验收与发布证据

## 最终公开发布与外部安装（2026-12-02）

- 公开包：[TangShiJi/moonicap@0.1.0](https://mooncakes.io/docs/TangShiJi/moonicap%400.1.0)。实时模块 API 返回 version=0.1.0、build_status=success、yanked=false，快照见 evidence/mooncakes-0.1.0.json。
- 发布源码为 `911f6f5b83b7dfda68a221dbf1e9aeb5d45cb070`；[发布工作流 46845322587](https://github.com/TangShiJi/moonicap/actions/runs/46845322587) 成功。
- 同一源码的 [CI 46845316351](https://github.com/TangShiJi/moonicap/actions/runs/46845316351) 成功，包含四目标各 24 项测试、三个示例和独立 c-icap 九场景测试。evidence/cicap-interop.json 来自该工作流产物。
- [仓库外安装工作流 46845508566](https://github.com/TangShiJi/moonicap/actions/runs/46845508566) 成功：不检出源码，临时目录执行 moon add、四目标检查/测试，并原生运行公开 API 的完整 Preview/100/续传/204 断言和非法报文检查。消费者的测试函数数为 0，实际行为断言由可执行 verify 程序运行。
- 生产库十个 MoonBit 文件，非空且非注释源码 1481 行；排除测试、生成接口、文档和模板。数量只是审计数据，不代替上述行为。
- 发布所用临时加密 GitHub Secret 已删除；仓库和本地源码不保留发布凭据。
- 本次为独立新项目，不以 MoonCDDL 的维护或历史代码重复申报。申报素材为工具辅助事实底稿，正式申报书仍须按章程由参赛者本人撰写。

## 已完成的代码与互操作验证

2026-12-02，[CI 46845056078](https://github.com/TangShiJi/moonicap/actions/runs/46845056078) 对提交 `6f30a8cccaaaba6ab478ee549f9e9b5cc0132892` 完成格式、四目标检查/测试、Release 构建、三个示例和包内容审计。每目标 24 项测试，共 96 次，测试内部另含随机/变异/拆分边界循环，不能将循环次数冒充测试函数数。

独立互操作使用 c-icap 0.5.10 echo 的真实 TCP 连接：OPTIONS、REQMOD 和 RESPMOD 完整传输，以及预览 0、3、完整长度的 9 个场景通过。原始报告见 [evidence/cicap-interop.json](evidence/cicap-interop.json)，更早的成功运行 [46844010728](https://github.com/TangShiJi/moonicap/actions/runs/46844010728) 也保留。所有字节值、NUL、0xFF 和 CRLF 均保留；不以 echo 服务证明杀毒引擎结果。

生产实现包含 model、uri、reader、writer、chunk_extensions、stream、session、capabilities、http_adapter、driver；源码为 MoonBit，Python 只提供验证连接宿主。未将模板、测试、生成接口或文档计作核心实现。所有测试与示例的作用和表示边界见 ACCEPTANCE.md、COMPATIBILITY.md。

## 公开发布核验入口

包名 `TangShiJi/moonicap@0.1.0`，安装命令 `moon add TangShiJi/moonicap@0.1.0`。发布结果由 Mooncakes 实时 API 与仓库外消费者共同核对；本页在仓库中追加实际结果，不能把计划的发布描述为已成功。

独立消费者工作流不检出本仓库，在临时目录下载公开包，四目标检查并原生运行 Preview→100→续传→204 的完整驱动断言，以及反例拒绝。消费者自身没有测试文件时 moon test 数量为 0，实际断言由其可运行程序执行，不能冒称为核心测试。
