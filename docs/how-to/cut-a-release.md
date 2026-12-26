# 执行一次版本发布

本清单把一次发布拆成可核对的操作步骤；**SemVer 递增规则、触发/阻断条件、tag 格式与完整流程的唯一权威是 [versioning-and-release.md](../reference/versioning-and-release.md)**，此处不复述规则，也不代替判断。

## 1. 发布前核对

- [ ] 逐项对照 [versioning-and-release.md](../reference/versioning-and-release.md) 的「触发条件」与「阻断条件」，确认本次允许发版并确定版本号。
- [ ] 复查 [third-party-licenses.md](../reference/third-party-licenses.md)：所有「待核实」项已按实际引入版本的 LICENSE 核实并更新，应用 `rawfile/license/` 声明齐备。
- [ ] 检查 [dependency-governance.md](../reference/dependency-governance.md) 与 `scripts/deps-audit.*` 结果，确认无黑名单命中。
- [ ] 确认 `main` 干净、无未解决冲突或未审 PR，且无未披露的 `BREAKING CHANGE`（披露规则见 [commit-conventions.md](../reference/commit-conventions.md)）。

## 2. 准备 release 分支与 CHANGELOG

- [ ] 按 [versioning-and-release.md](../reference/versioning-and-release.md) §3 步骤 1–2 从 `develop` 建 `release/vX.Y.Z`，整理 [CHANGELOG.md](../../CHANGELOG.md) 的 `[Unreleased]` 段落，并保持 CHANGELOG 版本号与后续 tag 一致。
- [ ] 提交准备变更（英文 Conventional Commits，见 [commit-conventions.md](../reference/commit-conventions.md)）。

## 3. 跑发版门禁

- [ ] 在 release 分支执行统一门禁的发版模式：

```bash
bash scripts/gate.sh --release
```

```powershell
powershell -File scripts/gate.ps1 --release
```

- [ ] 门禁失败须定位并修复失败步骤，不得跳过或加 `--skip-deps-audit` 蒙混过关；脚本细节见 [scripts.md](../reference/scripts.md)。

## 4. 合入、打 tag 与收尾

- [ ] 按 SSOT §3 步骤 4–7 完成 PR + Squash merge 到 `main`、在 `main` 上打 annotated tag、推送 tag 与分支、创建 GitHub Release（正文取自 CHANGELOG 对应段落）、合回 `develop` 并删除 release 分支。
- [ ] 若为预发布，按 SSOT「预发布（-rc）流程」处理并勾选 Pre-release。
- [ ] 常见坑（tag 已推送后漏改 CHANGELOG、rc 直接转正、忘记合回 `develop` 等）见 [versioning-and-release.md](../reference/versioning-and-release.md) §6 与 [常见坑](../explanation/pitfalls.md)。
