# 对照 abc2midi 的验收自查

核查日期：2026-12-27。参照为 [Milky2018/abc2midi](https://github.com/Milky2018/abc2midi/tree/316a1e7c4390df7617de634b6dbe50d93ce9af64)，固定提交 `316a1e7c4390df7617de634b6dbe50d93ce9af64`。用户转述的“约70分”是参考背景，不是公开评分公式，本记录不推算 MoonICAP 的数值分数。

## 核查方法和结论

查阅参照仓库 README、目录、模块元数据、AST/错误模型、rational API 与 CI 定义，核实其公开包状态及最新 CI 结果。没有运行音乐转换、音频或浏览器工作室，不将 README 的全部功能声明当成已逐项验证的事实；没有复制参照源码、工作流正文或音乐素材。

MoonICAP 已形成可公开安装、调用、运行示例、验证反例、独立服务互通的工程闭环。该交付链条可与参照的库/CLI/示例/测试/CI 方式对照。参照的产品展示和领域功能面更广；MoonICAP 的重点是协议内核正确性、客户端状态、资源边界和宿主接入，不能用跨领域功能数或测试数量证明分数相等。

## 逐项比较

| 维度 | 参照的已查看事实 | MoonICAP 的现状和判断 |
|---|---|---|
| 可用产物 | README 提供库安装、CLI、浏览器工作室及文件导出入口 | 公开库、二进制安全 CLI、三类宿主示例；交付形态成立，交互展示弱于浏览器工作室 |
| 核心闭环 | 声明从输入解析、编译至导出；AST 区分解析、编译和文件错误 | 协商 → 请求编码 → Preview/100/后缀续传 → 修改/未修改/拒绝；宿主错误单独返回，非演示打印占位 |
| 可安装使用 | Mooncakes 0.1.1 的状态及公开安装入口已核实 | 0.1.4 注册中心成功，独立新模块下载安装，四目标各 8 项消费者测试和完整交互通过；11 个生产源码文件与公开安装包逐一对齐 |
| 代码组织 | 解析、数据模型、算术、结构、编译、文件输出分文件 | 报文模型、读取、写入、分片、会话、协商和 HTTP 适配分层；公开接口由 moon info 生成 |
| 错误合同 | AbcError 类型及带位置的诊断；Rat::new 明确说明零分母会 panic | Result 区分 Incomplete/Malformed/LimitExceeded，事务状态 Broken 防复用；更详细的调用合同已补 API_GUIDE.md |
| 标准与反例 | README 声明 ABC 2.1 能力；本次未运行其音乐语义测试，不判断其完整一致性 | 对照 RFC 3507 复核；40 项/目标，45 条独立原始报文，保留旧版误拒/误放记录；互操作宽容及未实现部分明确披露，不宣称完整严格 RFC 认证 |
| 可运行说明 | 有 CLI 命令、示例目录和浏览器入口 | 原 README 片段缺少完整工程上下文；本轮补 QUICKSTART.md，从公开包到带断言的完整主程序，已在独立模块实际运行 |
| 自动化 | stable_check.yml 覆盖 Linux/macOS/Windows，四目标 debug/release | 原先 Linux CI 加本地 Windows；本轮新增 macOS/Windows 自动任务，保留 Linux c-icap 九场景验证，覆盖版本门禁、检查、构建、测试和示例 |
| 性能陈述 | 本次未进行参照性能测量 | 本轮重测同一小报文基线，中位 2099.72 ms/100000 次解码；明确包含启动、不含构建，不与音乐软件比较速度 |
| 开源与维护 | 模块声明 Apache-2.0，有连续历史和成功 CI | 原创协议 Apache-2.0，改编 GitHub 工作流保留 MIT 通知；有 CHANGELOG、CONTRIBUTING、SECURITY、源码和原始验收记录 |

## 本轮补齐的交付差距

1. 新增 macOS/Windows 的自动检查、四目标 debug/release 测试、native CLI 构建和三个可执行示例。Linux 继续独立验证 c-icap；不能把四个编译后端等同于三种宿主操作系统。
2. 提供可以直接复制的公开安装教程，并实际运行教程代码；完整教程展示模拟输入，明确区分它与真实 TCP 互操作。
3. 补充 API 入口、顺序、错误、状态及宿主责任的文档，让使用者能理解协议内核的边界。
4. 新工具链重测基准并保留所有五次样本，避免继续把旧工具链数字当成当前性能。

## 结果与复核入口

三操作系统任务已全部通过：[CI 52085320087](https://github.com/TangShiJi/moonicap/actions/runs/52085320087)，源码 `051254edc471cd3ae0629cda2961baf648e36319`。Windows 和 macOS 均完成版本门禁、格式、四目标检查、debug/release 测试、native CLI 构建和三个运行示例；Linux verify 另通过独立 c-icap。jobs 原始状态保存于 evidence/portable-hosts-review.json。核心包仍为 0.1.4；本轮只改 CI、说明和测量记录，不需要为了工作流变化重新发布同一套协议实现。

- [参照 CI：51307483887](https://github.com/Milky2018/abc2midi/actions/runs/51307483887)
- [本项目 CI](https://github.com/TangShiJi/moonicap/actions/workflows/ci.yml)
- [公开安装和标准复核证据](RELEASE_EVIDENCE.md)
- [可复制教程](QUICKSTART.md)、[API 说明](API_GUIDE.md)、[标准边界](STANDARD_REVIEW.md)

判断是“按申报的客户端内核范围已有完整、可复现的工程交付”，不是“已获得70分”或“保证通过”。外部服务的厂商认证、真实扫描引擎结果和所有 RFC 输入的形式化一致性都没有被上述自查证明，终审仍以主办方截止快照及实际行为测试为准。
