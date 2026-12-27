# 验收、发布与许可修复证据

## 0.1.3 截止前复核（2026-12-27）

- 发布源码树：GitHub `862e0b6556ba260e52c6df7eeead00cbd593080d`，tree `85ebc64757f72ee9110ea6d820693343bf72f6e1`。本地正常 Git 推送遇连接重置后，经 GitHub Git Data API 保留两次变更及父提交上传；核对本地与远端树完全相同。
- 编译器：`moonc v1.0.0-rc3+59b6157b9 (2026-12-22)`。本地四目标 debug/release 每目标 32 项通过，三个示例通过，36 条原始 wire 测试零失败，MIT 通知检查通过。
- [CI 52081963927](https://github.com/TangShiJi/moonicap/actions/runs/52081963927) 成功；包含编译器门禁、检查、构建、四目标 debug/release 测试、示例和独立 c-icap 九场景。原始报告保存为 `evidence/toolchain-0.1.3.json`、`evidence/wire-acceptance-0.1.3.json`、`evidence/cicap-interop-0.1.3.json`。
- 执行 `moon publish` 返回 200；随后公开注册中心 [0.1.3 manifest](https://mooncakes.io/api/v0/manifest/TangShiJi/moonicap@0.1.3) 返回 `build_status=success`、`yanked=false`，原始快照见 `evidence/mooncakes-0.1.3.json`。本次使用本地已有凭据发布，未创建新的 GitHub Secret。
- [外部消费者 52082039058](https://github.com/TangShiJi/moonicap/actions/runs/52082039058) 成功：不检出源码，直接安装 0.1.3，四目标检查，运行 Preview/100/后缀续传/204、合法/非法 ISTag 以及新增的完整正文预算和小分块续传断言。Windows 上的独立临时模块也从注册中心安装后运行成功；均无本地 path 引用。
- 分发包复查排除 Python 缓存，保留 LICENSE、NOTICE 和 GitHub MIT 授权原文。协议公开 API 未变（生成接口只有新工具链的文件头变化）。历史证据不覆盖或删除。
- [最终九项核查](DECEMBER_FINAL_REVIEW.md) 对应本次赛事指南；最终是否通过由主办方按截止快照评定。

## 0.1.2 最终验收强化（2026-12-07）

- 发布源码 `6f9ca8caf1b7af09b2a89ebed1fcd01ce0aebd74`；[CI 47776730806](https://github.com/TangShiJi/moonicap/actions/runs/47776730806) 成功，包含四目标各 29 项测试、三个示例、36 条独立原始报文、独立 c-icap 九场景与 MIT 通知检查。
- 0.1.1 源码基线在同一批 36 条报文中有 8 个不符（1 次误拒、7 次误放）；本版为 0 个不符。旧报告没有删除，见 evidence/wire-baseline-0.1.1.json；本版 CI 原始报告见 evidence/wire-acceptance-0.1.2.json 和 evidence/cicap-interop-0.1.2.json。能力合并与终态残留的额外回归见 acceptance_wbtest.mbt。
- [发布 47776881208](https://github.com/TangShiJi/moonicap/actions/runs/47776881208) 成功；[公开包 0.1.2](https://mooncakes.io/docs/TangShiJi/moonicap%400.1.2) 返回 version=0.1.2、build_status=success、yanked=false，元数据快照见 evidence/mooncakes-0.1.2.json。
- [外部消费者 47777016268](https://github.com/TangShiJi/moonicap/actions/runs/47777016268) 成功：未检出仓库，直接下载 0.1.2、四目标检查并原生运行 Preview/100/续传/204；另断言重复 Methods 合并、空 ISTag 接受和非法引号拒绝。消费者自身测试函数为 0，行为断言由 verify 程序执行，核心 29 项测试在库 CI 独立执行。
- 发布用临时 GitHub Secret 已移除。协议代码仍为 Apache-2.0，GitHub 示例工作流的完整 MIT 通知和文件级划分保持有效。
- 本次针对历史未发布与校验误判教训的复现步骤及实际修复范围见 FINAL_ACCEPTANCE.md。以上记录是技术证据，不代表赛事组已经给出最终验收结论。

## 0.1.1 许可通知修复（2026-12-06）

- 源码：`030682ca694f6c890c343273f1a68fdce560c82f`。GitHub 示例工作流的文件头完整携带 GitHub 版权及 MIT 全文；独立原文见 LICENSES/GitHubDocs-MIT.txt，适用范围见 NOTICE。复审说明见 LICENSE_REVIEW_FIX.md。
- [CI 47631694966](https://github.com/TangShiJi/moonicap/actions/runs/47631694966) 成功：包含版权通知检查、四目标各 24 项测试、三个示例及独立 c-icap 九场景互操作。工作流本身的 [Copilot Setup Steps 47631627750](https://github.com/TangShiJi/moonicap/actions/runs/47631627750) 亦成功。
- [发布 47631765426](https://github.com/TangShiJi/moonicap/actions/runs/47631765426) 成功；[Mooncakes 0.1.1](https://mooncakes.io/docs/TangShiJi/moonicap%400.1.1) 返回 build_status=success、yanked=false，快照见 evidence/mooncakes-0.1.1.json。
- [外部安装 47631836180](https://github.com/TangShiJi/moonicap/actions/runs/47631836180) 成功：全新模块下载 0.1.1，四目标检查并原生执行公开 API 的预览/续传/204 和反例断言，无本地源码引用。
- 实际分发检查：git archive 的源码 ZIP 包含带完整行内 MIT 通知的工作流以及独立许可证和 NOTICE；moon package 的 ZIP 不包含工作流，但携带 LICENSE、NOTICE、LICENSES/GitHubDocs-MIT.txt。Windows CRLF 与上游 LF 文本归一化后相同，没有删改授权条款。
- 回归守卫已验证：删除行内版权行将失败，CRLF 完整副本通过；发布前也运行同一检查。该守卫不代表对所有版权问题的全面法律审查。
- 自有协议代码仍为 Apache-2.0；c-icap 仍是未打包/链接的外部测试服务。本次临时发布凭据已删除。

以下保留 0.1.0 历史记录；复审使用 main 当前受审树或 v0.1.1，以免仍引用旧版工作流。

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
