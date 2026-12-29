# Changelog

本文件记录 LiveHub 的所有显著变更，遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/) 结构，版本号遵循 [Semantic Versioning 2.0.0](https://semver.org/lang/zh-CN/)。

说明：

- 变更按 **Added / Changed / Deprecated / Removed / Fixed / Security** 分类记录。
- 未发布变更写在 `## [Unreleased]` 下；发版时整理为 `## [X.Y.Z] - YYYY-MM-DD` 并新开空 `[Unreleased]`。
- 版本号唯一来源是 Git annotated tag（`vX.Y.Z`），本文件版本段落必须与 tag 一致。
- 发布流程见 [docs/reference/versioning-and-release.md](./docs/reference/versioning-and-release.md)。

## [Unreleased]

## [0.1.0] - 2026-12-29

首个正式版本：建立跨厂商动态照片转换的技术基线、贡献治理与工程门禁。当前已实现的转换能力为华为单框架/双框架识别与华为 → Google Motion Photo（嵌入文件模式，XMP-GCamera），其余厂商路径仍在规划中，详见[支持格式矩阵](https://github.com/uilliu/livehub-docs/blob/main/docs/reference/supported-formats.md)。

### Added

- `livehub-core`：C++ 核心引擎，包含华为单/双框架动态照片识别、末尾元数据解析、XMP-GCamera 写入与华为 → Google Motion Photo 转换；统一错误码 `error_codes.h` 与错误处理。
- `livehub-core`：GTest 单元测试套件（28 项测试）与 CMake 构建配置。
- `livehub-harmonyos`：HarmonyOS 应用骨架、NAPI 桥接与 ArkTS UI 层（含权限、视频服务、预览与批量转换进度追踪）及 ArkTS 单元测试。
- 贡献者治理：`AGENTS.md` / `CONTRIBUTING.md`（源码根、`livehub-harmonyos/`、用户文档仓库三处逐字一致）、`SECURITY.md`、`CODE_OF_CONDUCT.md`。
- 工程规范 SSOT：版本与发布、分支与 worktree、提交与 PR 规范、日志、异常处理、依赖治理、第三方许可证与脚本契约。
- 跨平台配套脚本（`.sh` + `.ps1`）：`env-check`、`install-deps`、`preflight`、`build-core`、`deps-audit`、`check-doc-sync`、`check-commits`、`gate`，以及 GitHub Actions 门禁。
- 工程文档按 Diátaxis 重构为 tutorials / how-to / reference / explanation，用户文档独立维护在 `livehub-docs` 仓库。

### Changed

- 工程与用户文档拆分到独立仓库，跨仓库引用统一使用 canonical HTTPS URL，消除本机绝对路径引用。
- 统一换行规则（`.gitattributes`）与本地工具目录忽略规则；CMake 核心工程版本与首个发布版本对齐为 `0.1.0`。

### Fixed

- 修复多配置 CMake 生成器下 `ctest` 未带 `-C Debug` 导致「0 个测试被发现却返回成功」的门禁假绿，并新增零测试失败守卫。
- 修复 ArkTS 编译错误，确保 HAP 构建通过。

### Removed

- 删除阶段性计划、任务清单、临时原型、审核报告与待执行验证方案；原始调研作为不维护史料归档于用户文档仓库。

### Security

- 明确第三方许可证白名单（LGPL 仅动态链接 / MIT / BSD / Apache-2.0，禁 GPL/AGPL）与发版前严格审计；日志禁止输出密钥、Token、用户隐私与完整绝对路径。
