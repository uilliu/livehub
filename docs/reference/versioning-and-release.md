> 单源真理：本文件是 LiveHub 版本号与发布流程的唯一权威来源，其他文档只引用不复述。

# 版本与发布

一句话定位：LiveHub 遵循 **SemVer 2.0.0**，**只有版本发布才打 annotated tag**，禁止任何过程 tag；发布只在 `main` 上、门禁全绿、CHANGELOG 已更新时进行。

## 1. 语义化版本（SemVer 2.0.0）

版本号格式：`MAJOR.MINOR.PATCH`，预发布追加 `-rc.N`。

| 段 | 何时递增 | 示例 |
|----|---------|------|
| **MAJOR** | 不兼容的 API/格式/行为变更 | `1.0.0` → `2.0.0` |
| **MINOR** | 向后兼容的新功能 | `1.2.0` → `1.3.0` |
| **PATCH** | 向后兼容的缺陷修复 | `1.2.0` → `1.2.1` |
| **预发布** | 候选发布验证阶段 | `1.3.0-rc.1`、`1.3.0-rc.2` |

规则：

- `MAJOR/MINOR/PATCH` 为非负整数，不允许前导零。
- 递增某段时，其右侧段一律归零（如 `1.2.3` 出 MINOR → `1.3.0`）。
- 预发布 `-rc.N`：`N` 从 1 递增，正式版发布时去掉后缀（`1.3.0-rc.2` → `1.3.0`）。
- 版本号**唯一来源**是 Git annotated tag（`vX.Y.Z`）；`CHANGELOG.md` 与 tag 必须一致。

### tag 格式

- 格式：`vX.Y.Z`（带 `v` 前缀），预发布为 `vX.Y.Z-rc.N`。
- 必须为 **annotated**（`git tag -a`，含说明），**禁止 lightweight tag**。

## 2. 何时发版（Agent 自主发版判定）

Agent 可自主发版，但必须**同时满足**触发条件、**不命中**阻断条件。

### 触发条件（满足其一即可候选）

| 触发 | 说明 |
|------|------|
| 面向用户的修复/功能累积到可交付 | `develop` 上已有可对外发布的变更集合 |
| 修复了影响正确性/崩溃的缺陷 | 需要尽快交付的 PATCH |
| 破坏性变更合入 | 需要提升 MAJOR |
| 计划里程碑达成 | 与路线图对齐的 MINOR/MAJOR |

### 阻断条件（命中任一即**不得发版**）

| 阻断 | 说明 |
|------|------|
| 门禁（`scripts/gate.*`）未全绿 | 构建/静态检查/测试失败 |
| `CHANGELOG.md` 未更新 | 见 §3 步骤 2 |
| 存在未合入的 `BREAKING CHANGE` 说明缺失 | 破坏性变更未记录 |
| 目标 `main` 上有未解决冲突或未审 PR | 分支不干净 |
| 依赖审计（`scripts/deps-audit.*`）发现 GPL/AGPL/deprecated | 违反依赖治理，见 [dependency-governance.md](./dependency-governance.md) |
| 许可证合规文件缺失 | 见 [third-party-licenses.md](./third-party-licenses.md) |

## 3. 完整发布流程

> 前提：分支模型见 [branch-and-worktree.md](./branch-and-worktree.md)；提交规范见 [commit-conventions.md](./commit-conventions.md)。

1. **创建 release 分支**（从 `develop`）
   ```bash
   git switch develop && git pull --ff-only
   git switch -c release/vX.Y.Z
   ```

2. **更新 CHANGELOG**，把 `## [Unreleased]` 内容整理为 `## [X.Y.Z] - YYYY-MM-DD`，并新开空的 `[Unreleased]`。规范见 [CHANGELOG.md](../../CHANGELOG.md)。
   ```bash
   git commit -m "chore(release): prepare vX.Y.Z"
   ```

3. **门禁全绿**：在 release 分支跑 `scripts/gate.* --release`（Windows: `gate.ps1 -Release`，类 Unix: `gate.sh --release`），确保环境检查、严格依赖审计、三处文档副本同步、提交标题与 tag 检查、core 构建与 `ctest` 全部通过；脚本契约见 [scripts.md](./scripts.md)。

4. **PR 合入 `main`**（Squash merge），并将 release 分支也合回 `develop`。
   - 合并到 `main` 后，在 `main` 上打 annotated tag：
     ```bash
     git switch main && git pull --ff-only
     git tag -a vX.Y.Z -m "Release vX.Y.Z"
     ```

5. **推送 tag 与分支**
   ```bash
   git push origin main
   git push origin vX.Y.Z
   ```

6. **创建 GitHub Release**：以 tag `vX.Y.Z` 为目标，正文直接取自 CHANGELOG 对应段落。

7. **合回 `develop`**（把 `main` 的发布提交同步回集成分支），并删除 release 分支。
   ```bash
   git switch develop && git merge --ff-only main   # 或经 PR squash
   git branch -d release/vX.Y.Z
   git push origin --delete release/vX.Y.Z
   ```

### 预发布（-rc）流程

- 与正式发布相同，但 tag 用 `vX.Y.Z-rc.N`，GitHub Release 勾选 **Pre-release**。
- rc 阶段只修缺陷、不改功能；正式版发布时去掉 `-rc.N` 后缀。

## 4. 禁止事项

- ❌ 禁止 **过程 tag**：`merged/*`、`build/*`、按单次提交打的 tag、按日期打的 tag。
- ❌ 禁止 lightweight tag（必须 `git tag -a`）。
- ❌ 禁止在 `develop` 或临时分支上打发布 tag。
- ❌ 禁止 tag 与 CHANGELOG 版本号不一致。

## 5. 示例

✅ 正确：

```bash
git tag -a v1.0.0 -m "Release v1.0.0"
git tag -a v1.1.0-rc.1 -m "Release v1.1.0-rc.1"
```

❌ 错误：

```bash
git tag v1.0.0                      # lightweight，禁止
git tag merged/2026-05-20           # 过程 tag，禁止
git tag build-1234                  # 按提交打 tag，禁止
```

## 6. 常见坑

- **tag 已推送后才发现忘了更新 CHANGELOG**：不要移动已推送的 tag；改为发新的 PATCH 版本修正。
- **rc 直接转正**：正式版必须重新打去后缀的 tag，不要复用 rc tag。
- **release 分支忘记删**：合并回 `develop` 后立即删除，避免长期分叉。
- **只在 `main` 打 tag 却忘了同步 `develop`**：会导致后续 MINOR 基线错乱，务必执行步骤 7。
