> 单源真理：本文件是 LiveHub 配套脚本与门禁契约的唯一权威来源，其他文档只引用不复述。

# 配套脚本与门禁契约

一句话定位：所有脚本位于仓库根 `scripts/`，类 Unix / Git Bash 用 `.sh`，Windows PowerShell 5.1+ 用 `.ps1`，双入口行为对齐；统一契约见下表，规范正文只在本文件维护。

## 1. 全局约定

- 所有脚本在仓库根执行，自行定位仓库根；LF 换行；`.sh` 均使用 `set -euo pipefail`；不写本机绝对路径，不执行 `sudo` 或安装系统包。
- 退出码语义统一：`0` = 通过；`1` = 检查失败 / 门禁阻断；`2` = 用法错误（未知参数等）。失败信息以 `[FAIL] Step failed: <步骤名>` 命名失败步骤，辅助信息用 `[INFO]` / `[WARN]` / `[ OK ]`。
- 环境变量覆盖（仅用于定制 checkout 与负向自测，不改变默认行为）：
  - `DEPS_AUDIT_FILE` / `DEPS_AUDIT_LOCK_FILE`：指定替代清单 / 锁定文件；`DEPS_AUDIT_STRICT=1` 将「待核实」升为失败。
  - `DOCSYNC_REPO_ROOT` / `DOCSYNC_DOCS_ROOT`：指定三处文档同步检查的源码根与用户文档根。
  - `COMMITS_BASE` / `GATE_RELEASE_COMMIT_COUNT`：指定 `--release` 提交标题检查基线或回退条数。

## 2. 脚本清单

| 脚本 | 用途 | 平台入口 | 退出码语义 | 何时运行 |
|------|------|----------|------------|----------|
| `env-check` | 硬要求 `git`、`cmake >= 3.10`（须在 PATH）、C++ 编译器（g++ / clang++ / MSVC）；可选 `jq`/`yq` 仅提示 | `bash scripts/env-check.sh` / `powershell -NoProfile -File scripts/env-check.ps1` | 0 全满足；1 缺硬要求（诚实报 FAIL 并给安装/配置指引）；2 用法错误 | 环境搭建后、门禁首步、排查构建失败时 |
| `install-deps` | 仅打印各平台安装命令，不执行 sudo、不改系统 | `bash scripts/install-deps.sh` / `powershell -NoProfile -File scripts/install-deps.ps1` | 0 打印成功 | 缺依赖时获取安装指引 |
| `preflight` | 拒绝在 `main`/`develop` 直接运行；依次跑 `deps-audit`、`check-doc-sync`；再做 core 快速配置检查（`LIVEHUB_ENABLE_TESTS=OFF`，缺 cmake 或配置失败时 `[WARN]` 不阻断） | `bash scripts/preflight.sh` / `powershell -NoProfile -File scripts/preflight.ps1` | 0 通过；1 分支守卫或审计/同步失败；2 用法错误 | 每次提交前 |
| `build-core` | 配置、构建并测试 `livehub-core`（Debug + tests），以 `ctest -C Debug` 运行并拒绝「0 个测试被发现」的假绿 | `bash scripts/build-core.sh` / `powershell -NoProfile -File scripts/build-core.ps1` | 0 构建与测试通过；1 cmake/configure/build/ctest 或零测试发现；2 用法错误 | 改动 C++ 核心后、门禁第 4 步 |
| `deps-audit` | 扫描 `docs/reference/third-party-licenses.md` 与可选锁定清单（如 `livehub-harmonyos/oh-package-lock.json5`）；仅解析含组件列的清单表，整格匹配 GPL/AGPL、deprecated/departed、未知/无许可证与浮动版本，不误判政策正文 | `bash scripts/deps-audit.sh` / `powershell -NoProfile -File scripts/deps-audit.ps1` | 0 无违规；1 命中禁止/过时/未知许可或浮动版本（显式 `DEPS_AUDIT_FILE` 不存在亦为 1）；2 用法错误 | 新增/升级依赖、提交前、门禁第 2 步 |
| `check-doc-sync` | 校验 `AGENTS.md` 与 `CONTRIBUTING.md` 在 `livehub/`、`livehub/livehub-harmonyos/`、`livehub-docs/` 三处逐字一致（规范化换行后比对），并扫描三处文件不含本机绝对路径 | `bash scripts/check-doc-sync.sh` / `powershell -NoProfile -File scripts/check-doc-sync.ps1` | 0 一致且无绝对路径；1 不一致/缺文件/含绝对路径；2 用法错误 | 改动任一共享副本后、提交前、门禁第 3 步、CI |
| `check-commits` | 只读校验提交标题（默认最近 1 条，或 `--base REF` / `--range A..B` / `--subject`）；`--check-tags` 仅允许 annotated `vX.Y.Z`、`vX.Y.Z-rc.N` 发布 tag，禁止过程 tag 与 lightweight tag | `bash scripts/check-commits.sh` / `powershell -NoProfile -File scripts/check-commits.ps1` | 0 合规；1 标题或标签违规；2 用法错误 | PR 审查、发版预检（`gate --release` 自动调用） |
| `gate` | **统一门禁**：`env-check` → `deps-audit` → `check-doc-sync` → `build-core`（含 ctest）；失败即停并命名失败步骤 | `bash scripts/gate.sh [--release] [--skip-deps-audit]` / `powershell -NoProfile -File scripts/gate.ps1 [-Release] [-SkipDepsAudit]` | 0 全绿；1 任一步失败；2 用法错误 | PR 合入前与发版前 |

## 3. 门禁链与 `--release` 附加条件

顺序固定：`env-check` → `deps-audit` → `check-doc-sync` → `build-core`（configure + build + ctest）。`--skip-deps-audit` 仅用于临时诊断，不作为正式合入依据。

`--release` 在门禁链之前追加发布前置检查，并在链内收紧审计：

1. 工作树干净（`git status --porcelain` 为空）。
2. `CHANGELOG.md` 存在且含 `## [Unreleased]` 段落。
3. 提交标题与标签检查（调用 `check-commits --check-tags`）：标题按 `commit-conventions.md` 校验（`<subject>` ≤ 72 字符、全英文、无 CJK/需求编号/审查分级/日期）；为避免旧历史误报，检查范围按以下优先级确定——`COMMITS_BASE` 指定基线、否则最近 annotated `vX.Y.Z` tag 到 `HEAD`、否则最近 20 条提交（可用 `GATE_RELEASE_COMMIT_COUNT` 调整）；标签则全量检查。
4. `deps-audit` 以 `DEPS_AUDIT_STRICT=1` 运行，「待核实」许可证状态升为阻断。

## 4. 与 SSOT 规范的关系

本文件只定义脚本契约；规则正文与流程以各 SSOT 为准，此处仅引用不复述：

- 版本号、SemVer、annotated tag 与发版阻断条件：[versioning-and-release.md](./versioning-and-release.md)
- 许可证白名单、pin 版本与审计要求：[dependency-governance.md](./dependency-governance.md)、[third-party-licenses.md](./third-party-licenses.md)
- Conventional Commits 标题格式与禁用项：[commit-conventions.md](./commit-conventions.md)
- 分支模型、worktree 与 Squash merge：[branch-and-worktree.md](./branch-and-worktree.md)

## 5. 环境前置条件与诚实说明

- **硬前置**：`git`、`cmake >= 3.10`（必须在 PATH）、可用 C++ 编译器。`jq`/`yq` 可选。首次 CMake configure 会从网络拉取 googletest（FetchContent）。
- **CI**：`.github/workflows/build.yml` 覆盖 `main`、`develop`、`features/**` 的 push 与 PR；安装 `cmake g++ libgtest-dev`，并显式检查 cmake 是否存在——若 CI 环境无 cmake，门禁在 `env-check` 诚实报 FAIL，不静默跳过硬要求。CI 使用 `actions/checkout@v4` 并行检出 `livehub` 与 `livehub-docs`，通过 `DOCSYNC_DOCS_ROOT` 供 `check-doc-sync` 比对。
- **环境诚实性**：若 `cmake` 未进入 PATH（例如 Windows 上仅安装 Visual Studio 但未在 Developer Command Prompt 中运行），`env-check` 会给出配置提示并诚实返回 FAIL，不得通过修改脚本跳过硬要求或据此宣称门禁已通过。
- **文档同步前置**：默认从源码仓库根的上一级查找同级 `livehub-docs`；若该检出缺失，`check-doc-sync` 报 FAIL 而非跳过，可通过 `DOCSYNC_DOCS_ROOT` 指定实际位置。
