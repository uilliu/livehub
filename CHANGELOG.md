# Changelog

本文件记录 LiveHub 的所有显著变更，遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/) 结构，版本号遵循 [Semantic Versioning 2.0.0](https://semver.org/lang/zh-CN/)。

说明：

- 变更按 **Added / Changed / Deprecated / Removed / Fixed / Security** 分类记录。
- 未发布变更写在 `## [Unreleased]` 下；发版时整理为 `## [X.Y.Z] - YYYY-MM-DD` 并新开空 `[Unreleased]`。
- 版本号唯一来源是 Git annotated tag（`vX.Y.Z`），本文件版本段落必须与 tag 一致。
- 发布流程见 [docs/reference/versioning-and-release.md](./docs/reference/versioning-and-release.md)。

## [Unreleased]

### Added

- 贡献者治理：统一 `AGENTS.md` / `CONTRIBUTING.md` 三处逐字副本与渐进式披露路由。
- 工程规范 SSOT：版本与发布、分支与 worktree、提交与 PR 规范、日志、异常处理、依赖治理、第三方许可证、脚本契约。
- 配套脚本：`env-check` / `install-deps` / `preflight` / `build-core` / `deps-audit` / `check-doc-sync` / `check-commits` / `gate`（`.sh` + `.ps1`）与 CI 门禁。
- 工程文档重构为 Diátaxis（tutorials / how-to / reference / explanation），清理阶段性计划文档。
- 安全策略与贡献者行为准则（`SECURITY.md` / `CODE_OF_CONDUCT.md`）。

### Changed

- （待补充）

### Fixed

- （待补充）

### Removed

- （待补充）

### Security

- （待补充）

<!--
历史版本占位：正式发布后在此追加，例如：

## [1.0.0] - YYYY-MM-DD

### Added
- ...
-->
