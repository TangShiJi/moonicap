# 开源许可复审修复说明

对应失败项：`.github/workflows/copilot-setup-steps.yml` 保留了 GitHub Docs 示例及说明性注释，却只有 Reference 链接，没有随副本分发 GitHub 版权与 MIT 授权通知。

## 已修改的分发内容

1. 工作流文件头内嵌 `Copyright 2026 GitHub` 和完整 MIT 授权、条件、免责声明；单独复制该文件也保留通知。
2. `LICENSES/GitHubDocs-MIT.txt` 原样保存 GitHub Docs 的 LICENSE-CODE，核对 Git blob 为 `6bc46813523b6b375bd5c31e2b8c2d5a6a4f55e9`。没有用通用 MIT 文本替代 GitHub 的署名。
3. NOTICE、README 和申报书明确该工作流的来源与 MIT 适用范围，自有协议实现继续采用 Apache-2.0。不以 Reference 链接代替许可文本，也不把 GitHub 示例描述成自有原创代码。
4. CI 与发布前检查运行 `python scripts/check_license_notices.py`，检查独立许可证原文、文件内完整通知及 NOTICE 的路径关联。此检查针对已知副本，不冒充覆盖所有知识产权问题的法律审查。

## 发布范围核对

`moon package --list` 与实际 ZIP 核对表明 Mooncakes 包不包含 `.github/workflows/`，但新打包产物包含 LICENSE、NOTICE 和 LICENSES/GitHubDocs-MIT.txt。审核指出的工作流随 GitHub 源码分发，所以仍必须在 GitHub 受审树修复，不能以包中没有该文件作为豁免。

源码修复保留开发历史，不通过删除工作流或仅改写注释隐藏其来源。0.1.1 已携带更新后的许可材料，并完成公开发布和独立消费者安装验证；0.1.0 的旧发布与安装证据按历史保留。复审应提交当前 main 或 v0.1.1；新版本发布和验证的具体记录见 RELEASE_EVIDENCE.md。

本项修复不是更换 Apache-2.0，也不是因为 Apache-2.0 与 MIT 冲突；c-icap 仍是外部互操作测试进程，没有被复制、链接或打包进核心库。

依据：[GitHub Docs LICENSE-CODE](https://github.com/github/docs/blob/main/LICENSE-CODE)、原工作流头部保留的 GitHub Docs 示例出处。版权与许可全文随仓库和新发布材料提供。
