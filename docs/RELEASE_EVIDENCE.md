# 验收、发布与许可修复证据

## 0.1.5 按验收风险补强（2026-12-27）

- 源码 `abc55b503f5d9cb7451352a2a16854ce449a11eb`。内部评分假设与明确的官方规则分开记录于 REVIEW_GUIDE.md，没有将权重或项目分数冒称为官方结果。
- 四目标 debug/release 每目标 43 项核心测试通过；45 条独立 wire 语料零失败；CLI 新增 17 项黑盒合同检查，通过正常退出码验证坏输入而非把崩溃计作拒绝。`decode_required_headers` 明确只追加 RFC 必需头检查，不取代完整事务语义或声明严格实现全部 RFC。
- [本轮 CI 52124351782](https://github.com/TangShiJi/moonicap/actions/runs/52124351782) 的 Linux 与 Windows 任务已成功。Linux 原九场景 codec 验证之外，新增八场景直接将 c-icap TCP 响应送入 MoonBit ClientSession，以其动作发送续传并检查最终结果。报告分别为 evidence/cicap-interop-0.1.5.json、evidence/cicap-session-interop-0.1.5.json；CLI、wire、工具链报告亦保留。
- 公开 [0.1.5 manifest](https://mooncakes.io/api/v0/manifest/TangShiJi/moonicap@0.1.5) 实测 `build_status=success`、`yanked=false`。发布后 [外部消费者 52124423129](https://github.com/TangShiJi/moonicap/actions/runs/52124423129) 成功，含四目标各 8 项回归、完整事务及新增必需头 API 断言；不检出协议源码。Windows 独立临时消费者也成功安装和运行。
- 注册中心安装包中的根目录 12 个生产 MoonBit 文件与当前实现换行归一化后逐一相同，见 evidence/installed-source-0.1.5.json；避免仅上传 GitHub、遗漏发布新实现。
- 上一轮文档提交对应的 CI 52086199773 中 macOS 任务被取消，整次运行未成功；Linux/Windows 成功。记录保留，不将“曾经三宿主通过”当作所有后续版本均通过。本轮 macOS 是否成功以该工作流和追加的 jobs 状态为准，不预填结果。
- 后续实测确认：本轮 CI 52124351782 最终 success，Linux、Windows、macOS 三任务均成功；最终 jobs 状态已更新到 evidence/ci-0.1.5.json。前一条取消记录属于旧运行，不是本轮成功的替代证据。
- 主库仍为传输无关客户端协议引擎；CLI 累计字节重放仅是小规模验证适配器，八个 echo 场景不证明真实杀毒引擎结果、厂商认证或生产吞吐。README、教程及申报书的安装版本已同步到 0.1.5。

## 对照参照项目的工程交付复核（2026-12-27）

- [完整对照报告](REFERENCE_COMPARISON.md) 固定参照 abc2midi 的 `316a1e7c4390df7617de634b6dbe50d93ce9af64`；已查看 README、模块与目录、AST/错误模型、算术 API 合同及 CI，未复制其实现或音乐素材。参照的注册中心与 CI 事实保存于 evidence/reference-abc2midi.json；不据此伪造赛事分数或算法完整正确性的结论。
- 新增 macOS/Windows 自动验证，[三宿主 CI 52085320087](https://github.com/TangShiJi/moonicap/actions/runs/52085320087) 全部成功，对应源码 `051254edc471cd3ae0629cda2961baf648e36319`。两个新增宿主均完成版本、许可、格式、四目标检查、debug/release 测试、native CLI 构建和三个运行示例；Linux 继续独立服务互操作。jobs 状态见 evidence/portable-hosts-review.json。
- [QUICKSTART.md](QUICKSTART.md) 的两个文件已在独立消费者模块中实际运行，依赖为公开 0.1.4，无本地 path：四目标检查成功，输出并断言完整 Preview/100/后缀/204 路径。[API_GUIDE.md](API_GUIDE.md) 补充输入、输出、状态、错误与宿主责任。
- 使用 rc3 在 Windows 重新测量旧基准的同一工作负载；五次样本和计时边界见 BENCHMARKS.md 及 evidence/benchmark-review-0.1.4.json，不与参照音乐软件比较吞吐，也不把旧数字描述为当前结果。
- 本轮未修改协议实现，公开版本仍是 0.1.4；之前的公开包、安装、40 项/目标核心测试及 45 条独立报文证据继续有效。

## 0.1.4 标准边界与公开消费者复核（2026-12-27）

- 协议修复源码 `f3719e3c37b49a9810c1fbea083c0a5940501210`；后续消费者验证配置修复 `e9ab2b799b9a2733b287790c8780b92feca762a3`，后者不改变发布包中的协议实现。[标准复核](STANDARD_REVIEW.md) 列出条款、行为边界及原问题。
- 修复前八组新增测试全部失败，保留 `evidence/standards-unit-baseline-0.1.3.txt`；修复后四目标 debug/release 每目标 40 项通过。新增九条独立报文后共 45 条，0.1.3 CLI 有 3 个不符，0.1.4 为 0，旧报告没有覆盖删除。
- [最新 CI 52083980451](https://github.com/TangShiJi/moonicap/actions/runs/52083980451) 成功；对应源码的首轮 [CI 52083800446](https://github.com/TangShiJi/moonicap/actions/runs/52083800446) 也成功。后者原始产物保存为 `evidence/cicap-interop-0.1.4.json`（9 场景）、`evidence/wire-acceptance-0.1.4.json`（45 条）、`evidence/toolchain-0.1.4.json`（rc3）。
- `moon publish` 返回 200 后，另核实 [公开包 manifest](https://mooncakes.io/api/v0/manifest/TangShiJi/moonicap@0.1.4) 为 `version=0.1.4`、`build_status=success`、`yanked=false`；原始快照保留于 `evidence/mooncakes-0.1.4.json`。不把上传请求成功当成公开构建或安装成功。
- [外部安装 52083980732](https://github.com/TangShiJi/moonicap/actions/runs/52083980732) 成功：不检出本仓库，临时新模块从注册中心下载 0.1.4，四目标各 8 项实际消费者回归全部通过，并运行 Preview/100/仅续传后缀/204 完整交互、资源预算及合法/非法 ISTag 检查。Windows 本地独立模块亦通过同样四目标各 8 项测试，无 path 依赖。
- 首次外部验证 [52083847970](https://github.com/TangShiJi/moonicap/actions/runs/52083847970) 因验证工程的枚举引用缺少类型限定而失败，记录保留。后续将测试移至独立 library、使用 test 专用依赖并限定枚举，最终远程通过；没有把最初失败的测试称为通过，也没有通过忽略警告绕过检查。
- 检查/构建/测试、三示例、包分发内容及 MIT 通知守卫继续通过；公开 API 新增 `Capabilities.extension_methods`，直接构造此结构的调用方需补字段。其他函数签名不变。
- 从全新消费者的注册中心依赖目录逐文件核对根目录 11 个生产 `.mbt`（排除测试），Windows 换行归一化后与当前源码全部相同，校验记录见 `evidence/installed-source-0.1.4.json`，避免 GitHub 已修而发布包仍是旧实现。
- 宽容行为（例如某些响应允许省略 framing）及 userinfo、扩展方法、206 等边界明确写入 STANDARD_REVIEW.md；decode 的成功不是完整事务通过。以上是技术自查与实际发布证据，不代表主办方验收承诺。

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
