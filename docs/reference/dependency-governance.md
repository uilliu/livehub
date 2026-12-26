> 单源真理：本文件是 LiveHub 依赖治理（最小依赖、锁版本、许可证、审计、升级）的唯一权威来源，其他文档只引用不复述。

# 依赖治理

一句话定位：**最小必要依赖**、**锁定版本**、许可证**白名单**（LGPL 仅动态 / MIT / BSD / Apache-2.0，**禁 GPL/AGPL、禁 deprecated**）；新增/升级须在 PR 说明理由；用 `scripts/deps-audit.*` 审计。

> 组件清单与合规声明位置见 [third-party-licenses.md](./third-party-licenses.md)。

## 1. 核心原则

| 原则 | 说明 |
|------|------|
| 最小必要 | 能用标准库/现有代码解决，就不引新依赖 |
| 锁定版本 | 精确锁定版本（pin），不使用浮动范围（`^`/`~`/`*`/`latest`） |
| 许可证合规 | 只允许白名单许可证 |
| 可审计 | 所有依赖可被 `deps-audit` 枚举与检查 |
| 可替换 | 关键依赖（如 core 编解码）保持接口隔离，便于替换 |

## 2. 许可证白名单

| 许可证 | 允许 | 条件 |
|--------|------|------|
| LGPL（2.1/3.0） | ✅ | **仅动态链接** |
| MIT | ✅ | 保留声明 |
| BSD-2/3-Clause | ✅ | 保留声明 |
| Apache-2.0 | ✅ | 保留 NOTICE |
| GPL / AGPL | ❌ | 禁止 |
| deprecated / 无许可证 / 自定义 | ❌ | 禁止 |

命中黑名单即在 PR 阶段阻断，见 [versioning-and-release.md](./versioning-and-release.md) 的阻断条件。

## 3. 新增依赖

引入前必须：

1. 论证"为什么必须引"（标准库/现有代码为何不够）。
2. 查许可证是否在白名单。
3. 确认未 deprecated、有活跃维护。
4. 锁定确切版本。
5. 在 PR 描述里写明：**用途、许可证、版本、替代方案为何不可行**。
6. 同步登记 [third-party-licenses.md](./third-party-licenses.md)。

✅ PR 说明示例：
```
Add libexpat 2.6.2 (MIT) as XMP XML parser dependency.
Alternative: hand-rolled parser rejected (security & correctness).
Registered in third-party-licenses.md.
```

## 4. 依赖升级

升级同样要理由，遵循**升级阶梯**（按侵入性从低到高）：

| 阶梯 | 手段 | 适用 |
|------|------|------|
| 1 | PATCH 升级（缺陷/安全修复） | 优先 |
| 2 | MINOR 升级（兼容新功能） | 需验证 |
| 3 | MAJOR 升级（可能破坏） | 单独 PR + 迁移说明 + 回归 |

规则：

- 安全修复优先走阶梯 1，尽快合入。
- MAJOR 升级必须单独 PR，说明破坏点与迁移步骤，跑全量门禁。
- 升级后复查许可证（可能变化）并更新清单表版本。

## 5. 审计（deps-audit）

- 工具：`scripts/deps-audit.*`（Windows: `deps-audit.ps1`，类 Unix: `deps-audit.sh`）。
- 作用：枚举依赖、检查许可证黑名单、标记 deprecated、报告未锁定版本。
- 使用：
  ```bash
  # 类 Unix
  ./scripts/deps-audit.sh
  # Windows PowerShell
  ./scripts/deps-audit.ps1
  ```
- 门禁：审计发现 GPL/AGPL 或 deprecated 即**阻断发版**（见 [versioning-and-release.md](./versioning-and-release.md)）。

## 6. 常见坑

- **用浮动版本范围**：无法复现构建；必须 pin 精确版本。
- **静态链接 LGPL**：违反白名单条件；只允许动态。
- **引入 deprecated 库**：即便许可证合规也禁止；改用维护中的替代。
- **只加依赖不改清单表**：合规声明缺失；同步更新 [third-party-licenses.md](./third-party-licenses.md)。
- **MAJOR 升级混在功能 PR**：难以回滚；单独 PR。
