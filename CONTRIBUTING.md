# Contributing to LiveHub

AGENTS.md 优先：AI Agent 与人类贡献者动手前请先读 [AGENTS.md](AGENTS.md)，其中包含项目身份、硬目标、影响编辑方式的事实与按需深入路由。

> 本文件与 `AGENTS.md` 的**正本**位于源码仓库根，规范正本：[AGENTS.md](https://github.com/uilliu/livehub/blob/main/AGENTS.md)。`AGENTS.md` 与 `CONTRIBUTING.md` 在源码仓库根、`livehub-harmonyos/`、用户文档仓库三处保持**逐字一致**；修改任一处必须同步全部副本，规范正文只在正本维护，其余文档只引用不复述。

LiveHub 的初心是提供 Google / Apple / Huawei / Xiaomi / OPPO 等厂商动态照片方案互相转换能力，打破跨品牌分享隔阂；格式无损与正确性是硬目标。

## Quick Reference

- **分支**：`<type>/<kebab>`，无日期（细则见 [branch-and-worktree.md](https://github.com/uilliu/livehub/blob/main/docs/reference/branch-and-worktree.md)）
- **Worktree**：仓库根 `.worktrees/<kebab>`，合并后 `git worktree remove` + `git worktree prune`
- **合并**：PR + **Squash merge** 到 `develop`（线性历史），禁止直接向 `main`/`develop` 提交
- **提交与 PR 标题**：英文 Conventional Commits，唯一权威见 [commit-conventions.md](https://github.com/uilliu/livehub/blob/main/docs/reference/commit-conventions.md)
- **暂存**：`git add <具体文件>`，禁止 `git add .`
- **预提交**：`scripts/preflight.*`；**PR 前门禁**：`scripts/gate.*`（发版预检加 `--release`）
- **Tag**：禁止过程 tag，只有版本发布打 annotated tag `vX.Y.Z`

## 环境准备与构建

所有命令在仓库根执行；不依赖任何机器特定路径，跨平台按系统选 `.sh` 或 `.ps1`：

| 步骤 | 类 Unix / Git Bash | Windows PowerShell |
|------|--------------------|--------------------|
| 环境检查 | `bash scripts/env-check.sh` | `powershell -File scripts/env-check.ps1` |
| 安装依赖 | `bash scripts/install-deps.sh` | `powershell -File scripts/install-deps.ps1` |
| 提交前预检 | `bash scripts/preflight.sh` | `powershell -File scripts/preflight.ps1` |
| 构建并测试 core | `bash scripts/build-core.sh` | `powershell -File scripts/build-core.ps1` |
| 依赖审计 | `bash scripts/deps-audit.sh` | `powershell -File scripts/deps-audit.ps1` |
| 统一门禁 | `bash scripts/gate.sh` | `powershell -File scripts/gate.ps1` |
| 发版预检 | `bash scripts/gate.sh --release` | `powershell -File scripts/gate.ps1 --release` |

## 开发与提交流程

### 1. 建立隔离工作区

先同步 `develop`，再从 `develop` 建分支与 worktree（分支 `<type>/<kebab>` 与提交 type 对齐，不带日期）：

```bash
git switch develop && git pull --ff-only
git worktree add .worktrees/feat-apple-converter -b feat/apple-converter develop
cd .worktrees/feat-apple-converter
```

### 2. 开发、预检与提交

- 在 worktree 内改动；错误码只引用 `livehub-core/include/livehub/error_codes.h`，日志/异常/依赖按 [AGENTS.md](AGENTS.md) 与对应 SSOT 规范执行。
- 提交前跑预检，逐个暂存具体文件，并写英文 Conventional Commits：

```bash
bash scripts/preflight.sh
git add <具体文件>
git commit -m "feat(converter): add apple to google single framework path"
```

> 提交标题格式、type、scope、`BREAKING CHANGE` 与正反例以 [commit-conventions.md](https://github.com/uilliu/livehub/blob/main/docs/reference/commit-conventions.md) 为准；此处仅示例，不复述规则。

### 3. 提 PR 与审查

- 推送临时分支，向 `develop` 开 PR；**PR 标题即 Squash merge 后的 commit 标题**，必须符合英文 Conventional Commits。
- PR 描述写明动机、影响范围与**可复现验证证据**（测试名 + 输出、命令输出或截图路径）；门禁绿只是最小门槛，不替代证据与审查。
- 涉及新增/升级依赖时，说明用途、许可证、精确版本及替代方案为何不可行，并同步许可证清单与合规声明。
- 审查意见逐条回应后再合并；禁止 merge commit 破坏线性历史。

### 4. 门禁与合并清理

- PR 前跑 `scripts/gate.*` 全绿；发版分支另跑 `scripts/gate.* --release`。
- 由维护者 Squash merge 到 `develop`，随后清理 worktree 与分支：

```bash
cd ../..
git worktree remove .worktrees/feat-apple-converter
git worktree prune
git branch -d feat/apple-converter
```

## 文档同步矩阵

SSOT 规范只在源码仓库维护，共享副本用 canonical HTTPS 链接引用，不复制规范正文：

| 变更模块 | 需要同步的文档 / 副本 |
|----------|----------------------|
| `livehub-core` 错误码或异常传递 | [error-handling.md](https://github.com/uilliu/livehub/blob/main/docs/reference/error-handling.md)、[logging.md](https://github.com/uilliu/livehub/blob/main/docs/reference/logging.md) |
| 日志级别、事件名或脱敏 | [logging.md](https://github.com/uilliu/livehub/blob/main/docs/reference/logging.md) |
| 新增/升级依赖 | [dependency-governance.md](https://github.com/uilliu/livehub/blob/main/docs/reference/dependency-governance.md)、[third-party-licenses.md](https://github.com/uilliu/livehub/blob/main/docs/reference/third-party-licenses.md)、应用 `rawfile/license/` 声明 |
| 分支、worktree、合并策略 | [branch-and-worktree.md](https://github.com/uilliu/livehub/blob/main/docs/reference/branch-and-worktree.md)、三处 `AGENTS.md` / `CONTRIBUTING.md` 副本 |
| 提交或 PR 标题规则 | [commit-conventions.md](https://github.com/uilliu/livehub/blob/main/docs/reference/commit-conventions.md)、三处 `AGENTS.md` / `CONTRIBUTING.md` 副本 |
| 版本号、CHANGELOG 或 tag | [versioning-and-release.md](https://github.com/uilliu/livehub/blob/main/docs/reference/versioning-and-release.md)、`CHANGELOG.md` |
| 项目事实或文档入口变化 | 三处 `AGENTS.md` / `CONTRIBUTING.md` 逐字同步、`docs/README.md` |

> 三处指：源码仓库根、`livehub-harmonyos/`、用户文档仓库。任何副本与正本不一致即视为未完成。

## 版本发布

一句话红线：**只有版本发布才打 annotated tag（`vX.Y.Z`），门禁未全绿、CHANGELOG 未更新、许可证未核实或存在未解决的 BREAKING CHANGE 时不得发版**；完整触发/阻断条件与流程见 [versioning-and-release.md](https://github.com/uilliu/livehub/blob/main/docs/reference/versioning-and-release.md)。

## 语言约定

| 载体 | 语言 | 规则 |
|------|------|------|
| Git commit message / PR 标题 | **英文** | Conventional Commits；禁中文、需求编号、审查分级、日期 |
| 运行时日志 | **英文** | 结构化 `domain.event` + `code=`，禁止输出隐私与密钥 |
| 代码标识符与注释 | **英文** | 关键算法与公共接口用清晰英文注释 |
| 文档 | **中文为主** | 专业术语保留英文（如 Live Photo、NAPI、Squash merge、SemVer） |

## 提交前检查清单

- [ ] 分支 `<type>/<kebab>` 无日期，开发在 `.worktrees/<kebab>` 内完成
- [ ] `scripts/preflight.*` 与 `scripts/gate.*` 均退出 0
- [ ] 已暂存具体文件，无临时文件与构建产物入库
- [ ] commit 与 PR 标题为英文 Conventional Commits
- [ ] 声明的每项修复/验证均附可复现证据
- [ ] 文档同步矩阵涉及的规范与三处副本已逐字同步
- [ ] 未创建任何过程 tag 或 lightweight tag
