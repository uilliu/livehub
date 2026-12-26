> 单源真理：本文件是 LiveHub 分支模型与 worktree 工作流的唯一权威来源，其他文档只引用不复述。

# 分支与 Worktree

一句话定位：长期分支只有 `main`（发布）与 `develop`（集成）；临时分支 `<type>/<kebab>`、**不带日期**；一律走 PR + **Squash merge**（线性历史）；**禁止直接向 `main`/`develop` 提交**。

## 1. 分支类型

| 分支 | 角色 | 生命周期 | 说明 |
|------|------|---------|------|
| `main` | 发布分支 | 长期 | 只接受来自 release 的 squash merge；每次发版打 tag |
| `develop` | 集成分支 | 长期 | 接受所有临时分支的 squash merge |
| `<type>/<kebab>` | 临时工作分支 | 合并即删 | 见下表 |

临时分支的 `<type>` 与提交 type 对齐：

| type | 用途 | 示例 |
|------|------|------|
| `feat` | 新功能 | `feat/apple-converter` |
| `fix` | 缺陷修复 | `fix/hevc-tag` |
| `docs` | 文档 | `docs/release-guide` |
| `test` | 测试 | `test/detector-cases` |
| `refactor` | 重构 | `refactor/converter-simplify` |
| `perf` | 性能 | `perf/metadata-parse` |
| `build` | 构建/依赖 | `build/ffmpeg-lgpl` |
| `ci` | CI/脚本 | `ci/gate-workflow` |
| `chore` | 杂务 | `chore/deps-audit` |
| `revert` | 回滚 | `revert/bad-merge` |

### 命名规则

- 格式：`<type>/<kebab-desc>`，描述用 **kebab-case**（小写、短横线）。
- ❌ **禁止**日期/时间戳/序号：`feat/2026-05-20`、`fix/issue-123`、`feature/x-2` 一律不允许。
- ❌ **禁止**旧式前缀：`feature/`、`bugfix/` 改为 `feat/`、`fix/`。

✅ 正确：`feat/apple-converter`、`fix/hevc-tag`
❌ 错误：`feature/apple-converter`、`fix/2026-05-20-hevc`、`feat/apple-converter-2`

## 2. Worktree 工作流

目录规则：仓库根 `.worktrees/<kebab 路径>` —— 分支斜杠转短横线。

| 分支 | worktree 目录 |
|------|--------------|
| `feat/apple-converter` | `.worktrees/feat-apple-converter` |
| `fix/hevc-tag` | `.worktrees/fix-hevc-tag` |

### 创建 / 清理

```bash
# 创建 worktree（从 develop 拉出新分支）
git worktree add .worktrees/feat-apple-converter -b feat/apple-converter develop

# 完成并合并后清理
git worktree remove .worktrees/feat-apple-converter
git worktree prune
```

### 规则

- 只在仓库根 `.worktrees/` 下创建 worktree。
- ❌ 禁止在 `main` 工作树上直接开发。
- ❌ 禁止在仓库外路径（如 `~/tmp`）开发。
- 分支删除后必须 `git worktree remove` + `git worktree prune`，避免悬挂条目。

## 3. 合并策略：Squash merge

- 所有临时分支 → `develop`：PR + **Squash merge**（单条提交落到集成分支）。
- `develop` → `main`：经 release 分支走 PR + Squash merge（见 [versioning-and-release.md](./versioning-and-release.md)）。
- **线性历史**：禁用 merge commit（不产生 `Merge branch ...` 提交）。
- PR 标题即 squash 后的提交标题，须符合 Conventional Commits（英文，无前缀，subject ≤ 72）。

### 禁止直接提交

- ❌ `main`、`develop` 上**禁止**直接 `git commit` / `git push`。
- 分支保护：`main`/`develop` 要求 PR + 审查 + 门禁绿。

## 4. 典型流程

```bash
# 1. 从 develop 建 worktree + 分支
git worktree add .worktrees/feat-apple-converter -b feat/apple-converter develop

# 2. 在 worktree 内开发并提交（英文 Conventional Commits）
cd .worktrees/feat-apple-converter
git commit -m "feat(converter): add apple to google single framework path"

# 3. 推送、开 PR 到 develop，Squash merge

# 4. 清理
cd ../..
git worktree remove .worktrees/feat-apple-converter
git worktree prune
git branch -d feat/apple-converter
```

## 5. 常见坑

- **worktree 里 `develop` 过旧**：开 worktree 前先 `git fetch` 并确保 `develop` 最新，或在 worktree 内 `git rebase origin/develop`。
- **忘记 prune**：`git worktree list` 看到已删分支的残留条目时，跑 `git worktree prune`。
- **在 main 工作树开分支**：会污染发布树；一律 `.worktrees/`。
- **用 merge commit 合并**：破坏线性历史，CI 可能拒绝；坚持 squash。
- **分支名带日期**：违反命名规则，PR 模板/脚本会拒；用语义化 kebab 描述。
