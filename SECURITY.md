# 安全策略

LiveHub 处理用户的本地照片（含 EXIF/GPS 等隐私元数据），我们认真对待安全问题。请按本文件披露漏洞，**不要**在公开 Issue、讨论区或 PR 中披露未修复的漏洞细节。

## 支持的版本

仅对当前受支持的最新发布版本提供安全修复。历史版本用户请先升级至最新 `vX.Y.Z`。

## 如何报告

- 优先使用 GitHub 私密漏洞报告：仓库 **Security** 标签页 → *Report a vulnerability*（GitHub Security Advisory）。
- 若无法使用上述渠道，请联系维护者（在仓库 `README.md` 或组织主页留下的私密联系方式）；**不要**用公开渠道。
- 请在报告中包含：受影响版本（tag）、复现步骤、影响的组件（`livehub-core` / NAPI / `livehub-harmonyos`）、潜在影响与建议修复方向。请脱敏真实照片与个人信息，用构造样本复现。

我们会在确认后尽快评估并给出修复计划；修复发布前请保密。

## 范围与已知边界

- 本应用离线运行、不上传照片；安全问题主要集中在：恶意构造的动态照片文件导致的解析越界/崩溃、元数据注入、以及日志/导出中的隐私泄漏。
- **隐私红线**：日志与错误信息禁止输出密钥、Token、完整 GPS 坐标、文件内容或本机绝对路径；路径须脱敏为文件名或占位符。详见 [docs/reference/logging.md](docs/reference/logging.md)。
- 依赖与许可证安全：依赖须满足 [docs/reference/dependency-governance.md](docs/reference/dependency-governance.md) 的白名单与审计要求；引入已知高危或已废弃（deprecated）组件视为阻断项。

## 安全相关的工程约束

- 错误码与异常透传遵循 [docs/reference/error-handling.md](docs/reference/error-handling.md)，禁止静默吞掉错误。
- 第三方组件与许可证见 [docs/reference/third-party-licenses.md](docs/reference/third-party-licenses.md)。

感谢你帮助 LiveHub 更安全。
