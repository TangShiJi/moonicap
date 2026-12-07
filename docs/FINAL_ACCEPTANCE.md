# 最终验收的双向正确性与公开安装核对

初审通过后继续维护原申报方向，不以改申报范围掩盖实现缺陷。本次针对此前 NATS 未发布、CDDL 误拒/误放的教训，分别检查分发与语义。

## 1. 正确性：合法必须接受，违规必须拒绝

独立语料为 [fixtures/wire-acceptance.json](../fixtures/wire-acceptance.json)，含 36 条原始报文，提供可读 Latin-1 字符串、Base64 原字节、预期退出码及部分精确正文/状态断言。输入不调用本库编码器生成。合法报文退出 0，非法报文退出 2，真正截断退出 3；崩溃、超时或不符合预期均失败。

```bash
moon build --target native --release cmd/main
python scripts/check_wire_corpus.py --cli <CLI路径>
moon test --target all --deny-warn
```

从已发布 0.1.1 的源码 `030682c` 单独构建 CLI 作为基线，同一语料出现 8 个不符：空引号 ISTag 被误拒；未加引号/错误引号/超长 ISTag 及四种畸形 HTTP 起始行被误放。0.1.2 修复后 36 例全部符合预期。旧/新报告分别保存于 evidence/wire-baseline-0.1.1.json 与 evidence/wire-acceptance-0.1.2.json，保留失败而非删去反例。

另外新增五个参数化单元测试，覆盖重复 Methods 合并、ISTag 语法与长度、HTTP 起始行、终态后残留半条报文、头部控制字符及 SP/HT 边界。头部控制字符旧版测试原本通过，是强化防回退检查，不计作新发现漏洞。四目标每个 29 项测试不代表任意输入的形式化证明。

独立 c-icap 九场景真实 TCP 互操作仍运行，以避免只对自己构造的数据自洽。echo 服务不能证明所有厂商扫描行为；204 也不是病毒安全结论。行为边界继续见 COMPATIBILITY.md。

## 2. 发布：不能只在本地和 GitHub 存在

0.1.2 已同时取得 Mooncakes 构建成功/未撤回状态，以及不检出本仓库的消费者安装运行记录。消费者调用公开 API 完成预览/续传，并检查本次合法/非法回归。[发布与安装证据](RELEASE_EVIDENCE.md) 附准确源码、工作流及原始报告；不是仅凭本地构建或仓库存在判断公开可用。

## 3. 工程与开源

保持原创协议代码 Apache-2.0、GitHub 示例工作流 MIT 的文件级划分。CI 和发布前都校验完整版权/授权通知。README、公开 API、三个运行示例、CHANGELOG 和提交历史与发布版本对应。申报方向为客户端协议核心，宿主继续负责网络、TLS、认证及超时；不扩大为完整杀毒系统。

以上是可复现验收证据，不冒充赛事终审结果，也不以通过数量替代实际功能行为。
