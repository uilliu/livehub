> 单源真理：本文件是 LiveHub Git 提交与 PR 标题规范的唯一权威来源，其他文档只引用不复述。

# 提交与 PR 标题规范

一句话定位：遵循 [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/)，**全部英文**，格式 `<type>(<scope>): <subject>`；subject ≤ 72 字符、祈使句、首字母小写、无句尾句号。

## 1. 格式与字段

```text
<type>(<scope>): <subject>

[optional body]

[optional footer(s)]
```

- `type`：必填，与分支类型的 `<type>` 对齐（见 [branch-and-worktree.md](./branch-and-worktree.md)）。
- `scope`：建议填写，用 kebab-case，推荐 `core` / `harmonyos` / `napi` / `docs` / `ci` / `scripts` / `deps`。
- `subject`：≤ 72 字符，祈使句（add / fix / remove / update），首字母小写，无句尾句号，不用中文。
- `body` / `footer`：放背景、动机、迁移说明、需求编号、审查报告问题分级及 `BREAKING CHANGE`；不要把正文塞进标题。

## 2. type 列表

| type | 用途 | 对应分支 |
|------|------|---------|
| `feat` | 新功能 | `feat/<kebab>` |
| `fix` | 缺陷修复 | `fix/<kebab>` |
| `docs` | 文档 | `docs/<kebab>` |
| `test` | 测试 | `test/<kebab>` |
| `refactor` | 重构（不改变外部行为） | `refactor/<kebab>` |
| `perf` | 性能优化 | `perf/<kebab>` |
| `build` | 构建/依赖 | `build/<kebab>` |
| `ci` | CI/脚本 | `ci/<kebab>` |
| `chore` | 杂务/发布准备 | `chore/<kebab>` |
| `revert` | 回滚 | `revert/<kebab>` |

## 3. 明确禁止

标题中禁止出现：

- **中文**（如 `feat(core): 修复 hevc 标签`）。
- **需求/计划编号**（如 `T014`、`PHASE1`、`R02`）。
- **审查报告问题分级**（如 `P0`、`S1`）。
- **日期/时间戳**，以及冗长正文或大段解释塞进标题。

上述编号、分级与详细说明**只能**放在 PR 描述或提交正文的 `body` / `footer`，不得占用标题。

## 4. BREAKING CHANGE 与 SemVer 联动

- 不兼容的 API / 格式 / 行为变更：在 type/scope 后加 `!`（如 `feat(core)!: drop legacy motion photo path`），或在 footer 写 `BREAKING CHANGE: <说明>`（两者可同时出现）。
- footer 说明必须写清破坏点、影响范围与迁移步骤；同时更新 CHANGELOG 与用户可见说明。
- 破坏性变更驱动 MAJOR 递增（见 [versioning-and-release.md](./versioning-and-release.md)）；发版前必须完整披露，缺失披露阻断发版。

## 5. 正例

```text
feat(converter): add apple to google single framework path
fix(core): preserve hevc box order in motion photo output
docs: align contributor copies across repositories
refactor(napi): pass through core error codes unchanged
chore(release): prepare v1.2.0
```

## 6. 反例

```text
feat(core): 修复 hevc 标签写入失败
feat(core): T014 add apple to google single framework path
fix(core): P0 resolve hevc tag corruption
feat(core): 2026-05-20 add apple to google single framework path with full metadata rewrite
fix: Fixed the bug where the motion photo output could not be opened by some devices.
```

## 7. PR 标题与校验约定

- 仓库采用 PR + Squash merge（见 [branch-and-worktree.md](./branch-and-worktree.md)），**PR 标题即 squash 后的 commit 标题**，因此 PR 标题必须完全符合本文件规则。
- 校验脚本由 `scripts/` 下的提交检查工具实现，按本文件定义的格式与禁用项拒绝不合规标题；**本文件只约定规则，不指定或臆造具体脚本名**。工具实现变更须与本文件保持同步。
