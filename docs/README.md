# LiveHub 工程文档索引

按 [Diátaxis](https://diataxis.fr/) 四象限组织：教学（Tutorials）带新手跑通一次、操作清单（How-to）解决具体任务、参考（Reference）是权威规范、解释（Explanation）说明设计与取舍。

> 首次开工的 Coding Agent 请先读仓库根 [AGENTS.md](../AGENTS.md)；人类与 AI 贡献者请先读 [CONTRIBUTING.md](../CONTRIBUTING.md)。产品用户请前往 [livehub-docs 用户文档](https://github.com/uilliu/livehub-docs/blob/main/README.md)。

## 四象限

### Tutorials（教学：首次跑通）

| 文档 | 目标 |
|------|------|
| [首次构建与测试](./tutorials/build-and-test.md) | 从环境检查到 `livehub-core` 构建、`ctest` 与统一门禁 |

### How-to（操作清单：完成具体任务）

| 文档 | 目标 |
|------|------|
| [新增厂商转换路径](./how-to/add-format-converter.md) | 新增一种输入/输出转换路径时的检查清单与落点 |
| [执行一次版本发布](./how-to/cut-a-release.md) | 按 SSOT 完成 release 分支、CHANGELOG、门禁与 annotated tag |

### Reference（参考：单源真理 SSOT）

以下文件是工程规范的**唯一权威来源**，其他文档只引用不复述；修改任一规范须同步 [CONTRIBUTING.md](../CONTRIBUTING.md) 的文档同步矩阵与三处共享副本。

| 文档 | 权威范围 |
|------|---------|
| [branch-and-worktree.md](./reference/branch-and-worktree.md) | 分支模型、worktree 与 Squash merge |
| [commit-conventions.md](./reference/commit-conventions.md) | Git 提交与 PR 标题规范 |
| [dependency-governance.md](./reference/dependency-governance.md) | 最小依赖、锁版本、许可证白名单与审计 |
| [error-handling.md](./reference/error-handling.md) | 错误码单源、逐层透传与禁止静默 catch |
| [logging.md](./reference/logging.md) | 日志级别、事件名、脱敏与平台实现 |
| [third-party-licenses.md](./reference/third-party-licenses.md) | 第三方组件与许可证清单、合规声明位置 |
| [versioning-and-release.md](./reference/versioning-and-release.md) | SemVer 2.0.0、发版触发/阻断条件与 tag |
| [scripts.md](./reference/scripts.md) | 构建/审计/门禁脚本契约与用法 |

- 版本号与历史变更：[CHANGELOG.md](../CHANGELOG.md)（与 `versioning-and-release.md` 联动）。
- 错误码枚举本体：[error_codes.h](../livehub-core/include/livehub/error_codes.h)。
- 产品术语表 SSOT：[glossary.md](https://github.com/uilliu/livehub-docs/blob/main/docs/reference/glossary.md)（本仓库不另建术语表）。
- 支持格式矩阵：[supported-formats.md](https://github.com/uilliu/livehub-docs/blob/main/docs/reference/supported-formats.md)。

### Explanation（解释：设计背景与长期决策）

| 文档 | 内容 |
|------|------|
| [工程架构](./explanation/architecture.md) | 三层架构、模块职责、构建与数据流 |
| [MVP 架构设计](./explanation/mvp-architecture-design.md) | 长期技术决策、输出模式策略与风险缓解 |
| [常见坑与难排查缺陷](./explanation/pitfalls.md) | 术语歧义、平台能力边界、许可证与发版陷阱 |
| [长期方向规划](./explanation/roadmap.md) | 能力演进方向与待核实前提 |

## 与用户文档仓库的边界

| 主题 | 权威位置 |
|------|---------|
| 工程规范、构建、架构与贡献流程 | 本仓库 `docs/` 与根目录 `AGENTS.md` / `CONTRIBUTING.md` |
| 产品定位、用户操作、术语表、支持格式矩阵、路线图 SSOT、格式原理与原始调研归档 | [livehub-docs](https://github.com/uilliu/livehub-docs/blob/main/docs/README.md) |

跨仓库引用一律使用 `https://github.com/uilliu/livehub/blob/main/...` 或 `https://github.com/uilliu/livehub-docs/blob/main/...` canonical URL；禁止本机绝对路径或复制同一份规范。
