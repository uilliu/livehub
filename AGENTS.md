# AGENTS.md

LiveHub 是一个动态照片（Live Photo）跨厂商格式转换应用：在 Google Motion Photo、Apple Live Photo、Huawei Moving Photo、Xiaomi、OPPO 等厂商方案之间互相转换，打破跨品牌分享隔阂。HarmonyOS 首发，后续扩展其他平台。

一句话原则：**跨厂商动态照片格式转换，格式无损与正确性是硬目标**——宁可拒绝转换并返回明确错误码，也不输出损坏的动态照片或静默丢失元数据。

## 影响编辑方式的事实

### 架构与数据契约

- **三层架构**：`livehub-core`（C++ 核心：格式识别、元数据读写、转换）→ NAPI 桥接（边界透传错误码与数据）→ `livehub-harmonyos`（ArkTS 应用，HarmonyOS 首发）。改动须明确所属层，跨层错误不得吞掉或改写。
- **错误码单一来源**：`livehub-core/include/livehub/error_codes.h` 中的 `enum ErrorCode`。NAPI 与 ArkTS 逐层透传原始 `code`，不得自造或替换；新增错误码只改这一个文件，并同步 `errorCodeToString` 与日志事件实践。
- **异常传递**：禁止静默 `catch`。捕获后必须记录带 `code=` 的日志并向上传递，或显式降级并说明原因；用户可见文案走本地化资源，不在 core/NAPI 硬编码中文。
- **日志**：英文结构化消息、稳定事件名 `domain.event`、四级（ERROR/WARN/INFO/DEBUG）；core 经 hilog（tag `LiveHub`），ArkTS 统一走 `Logger.ets`，禁止页面直接调 hilog。ERROR 必带 `code=`，禁止输出密钥、Token、用户隐私与完整绝对路径，路径须脱敏为文件名或占位符。

### 治理与协作纪律

- **依赖治理**：最小必要依赖、精确 pin 版本（禁浮动范围）、许可证白名单（LGPL 仅动态链接 / MIT / BSD / Apache-2.0），禁止 GPL/AGPL 与 deprecated；新增/升级须在 PR 说明理由并同步第三方许可证清单与合规声明。
- **版本与 tag**：SemVer 2.0.0；版本号唯一来源是 Git annotated tag（`vX.Y.Z`），只有版本发布才在 `main` 上打 tag，禁止过程 tag 与 lightweight tag。
- **提交与分支**：英文 Conventional Commits；临时分支 `<type>/<kebab>` 不带日期；PR + Squash merge 保持线性历史，禁止 merge commit。
- **文档单点与副本**：本文件与 `CONTRIBUTING.md` 在源码仓库根、`livehub-harmonyos/`、用户文档仓库三处逐字一致；改动任一处必须同步全部副本，规范正文只维护在源码仓库，其他文档只引用不复述，禁止另立一套规范。
- **链接约束**：禁止目录外/local 绝对路径引用；共享副本中只允许 `docs/README.md`、`AGENTS.md`、`CONTRIBUTING.md` 这类三处都存在的仓库相对链接，规范一律使用 canonical HTTPS URL（见文末路由表）。

## 命令

所有脚本在仓库根执行，均提供 `.sh`（类 Unix / Git Bash）与 `.ps1`（Windows PowerShell）双入口，行为一致；下表以 `.*` 书写，两种入口等价。

| 命令 | 用途 |
|------|------|
| `scripts/env-check.*` | 检查 git、CMake ≥ 3.10、C++ 编译器等构建前置条件 |
| `scripts/install-deps.*` | 安装或提示项目所需依赖 |
| `scripts/preflight.*` | 提交前预检：拒绝在 `main`/`develop` 运行、依赖审计、三处文档副本同步检查、core 快速配置检查 |
| `scripts/build-core.*` | 配置并构建 `livehub-core`（Debug + tests），运行 `ctest` |
| `scripts/deps-audit.*` | 枚举依赖，检查许可证黑名单、deprecated 与未锁定版本 |
| `scripts/check-doc-sync.*` | 校验三处 `AGENTS.md` / `CONTRIBUTING.md` 逐字一致且无本机绝对路径 |
| `scripts/gate.* [--release]` | **统一门禁**：env-check → deps-audit → check-doc-sync → build core → ctest；`--release` 追加干净工作树、`CHANGELOG.md` `[Unreleased]`、严格依赖审计、提交标题与 tag 检查，用于发版预检（契约见 scripts.md） |

常见调用（按平台任选其一）：

```bash
bash scripts/env-check.sh
bash scripts/preflight.sh
bash scripts/gate.sh
bash scripts/gate.sh --release
```

```powershell
powershell -File scripts/env-check.ps1
powershell -File scripts/gate.ps1 --release
```

`scripts/gate.*` 是 PR 与发版前的统一门禁，不要以单独跑 `build-core` 或 `preflight` 代替；门禁失败须定位并修复失败步骤，不得跳过。

## 验证证据

- 任何「已修复 / 已验证」声明必须绑定**可复现证据**：测试名 + 输出、命令输出或截图路径。**无证据 = 未完成**。
- 证据必须能由他人在当前仓库复现；仅声明「已通过」「已检查」或贴出未执行命令的预期输出无效。
- 门禁绿是**最小门槛，不是充分条件**；格式/元数据类改动须附转换前后断言（格式识别、关键元数据、视频流完整性）与对应测试输出，不能只报构建通过。
- 纯文档宣称已实现的能力（纸面交付）视为缺陷，不得宣称已完成。

## 禁止事项（以及应该怎么做）

| 禁止 | 应该 |
|------|------|
| 中文 commit message | 英文 Conventional Commits（`<type>(<scope>): <subject>`） |
| commit 标题含需求/计划编号、审查报告问题分级或日期 | 编号与分级只进 PR 描述或 commit body/footer，标题保持语义化英文 |
| 为非版本发布打 tag（过程 tag，如 `merged/*`） | tag 只用于版本发布，分支追溯靠 squash 提交与 PR 描述 |
| lightweight tag | 版本发布仅 `git tag -a vX.Y.Z -m "Release vX.Y.Z"` |
| 日期/时间戳/序号命名分支 | `<type>/<kebab>` 语义化短横线描述 |
| worktree 建在目录外、合并后不清理 | 只在 `.worktrees/<kebab>` 创建，合并后 `git worktree remove` + `git worktree prune` |
| 静默 catch / 吞掉错误码 | 记录带 `code=` 的日志并透传原始 code，或显式降级并说明 |
| 日志输出密钥、Token、用户隐私、完整绝对路径 | 脱敏，仅保留文件名或 `<path>` 占位 |
| 硬编码 GPL 组件、静态链接 LGPL、浮动依赖版本 | 严守白名单、LGPL 仅动态链接、精确 pin 版本，跑 `scripts/deps-audit.*` |
| `git add .` | `git add <具体文件>` 逐个暂存 |
| 直接向 `main`/`develop` 提交 | 临时分支 + worktree + PR + Squash merge |
| 在文档中写本机绝对路径或引用仓库外路径 | 仓库相对链接或 canonical HTTPS URL |
| 改单源规范不同步副本、或另立一套规范 | 单点修订、三处逐字同步，其他文档只引用不复述 |

## 按需深入路由（不要一次性全读）

| 需求 | 起点 |
|------|------|
| 分支模型、worktree 与 Squash merge | [branch-and-worktree.md](https://github.com/uilliu/livehub/blob/main/docs/reference/branch-and-worktree.md) |
| 提交与 PR 标题唯一规范 | [commit-conventions.md](https://github.com/uilliu/livehub/blob/main/docs/reference/commit-conventions.md) |
| 错误码单源与异常透传 | [error-handling.md](https://github.com/uilliu/livehub/blob/main/docs/reference/error-handling.md) |
| 日志级别、事件名与脱敏 | [logging.md](https://github.com/uilliu/livehub/blob/main/docs/reference/logging.md) |
| 依赖引入、升级与审计 | [dependency-governance.md](https://github.com/uilliu/livehub/blob/main/docs/reference/dependency-governance.md) |
| 第三方组件与许可证清单 | [third-party-licenses.md](https://github.com/uilliu/livehub/blob/main/docs/reference/third-party-licenses.md) |
| SemVer、发版流程与 tag | [versioning-and-release.md](https://github.com/uilliu/livehub/blob/main/docs/reference/versioning-and-release.md) |
| 人类贡献者与 Agent 共用的流程 | [CONTRIBUTING.md](CONTRIBUTING.md) |
| 工程文档结构入口 | [docs/README.md](https://github.com/uilliu/livehub/blob/main/docs/README.md) |
