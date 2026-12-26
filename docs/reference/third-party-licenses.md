> 单源真理：本文件是 LiveHub 第三方组件与许可证清单的唯一权威来源，其他文档只引用不复述。

# 第三方许可证

一句话定位：所有第三方组件必须落在**许可证白名单**内（LGPL 仅动态链接 / MIT / BSD / Apache-2.0），**禁止 GPL/AGPL**；合规声明放在应用 `rawfile/license/`；不确定的项**诚实标注"待核实"**，不得臆断。

> 白名单与审计规则见 [dependency-governance.md](./dependency-governance.md)；本清单是其合规落地。

## 1. 组件清单

| 组件 | 用途 | 许可证 | 链接方式 | 状态 |
|------|------|--------|---------|------|
| **FFmpeg** | 音视频解码/转码（core） | LGPL-2.1+ | **动态链接**（`.so`） | 已确认（须保持 LGPL 构建，禁用 GPL 组件） |
| **libmphoto** | 华为 Moving Photo 元数据读写 | MIT | 静态/动态 | 待核实（以实际引入版本 LICENSE 为准） |
| **Adobe XMP Toolkit (XMPCore)** | XMP 元数据解析/写入 | BSD-3-Clause | 源码/静态 | 待核实（确认具体版本与文件） |
| **libexpat** | XML 解析（XMP 依赖） | MIT | 静态/动态 | 待核实（随 XMP 依赖引入时核实） |

> 说明：表中"待核实"表示尚未以实际引入的源码/二进制 LICENSE 文件逐字确认。**在正式发版前必须逐项落实**并更新本表状态（见 §4）。

## 2. 白名单策略

| 许可证 | 是否允许 | 条件 |
|--------|---------|------|
| LGPL（2.1/3.0） | ✅ 允许 | **仅动态链接**，且允许用户替换库 |
| MIT | ✅ 允许 | 保留版权与许可声明 |
| BSD（2/3-Clause） | ✅ 允许 | 保留版权与许可声明 |
| Apache-2.0 | ✅ 允许 | 保留 NOTICE |
| GPL / AGPL | ❌ 禁止 | 传染性强，与分发模型冲突 |
| 未知/自定义/无许可证 | ❌ 禁止 | 补齐许可证前不得引入 |

规则：

- **LGPL 必须动态链接**：FFmpeg 以 `.so` 形式随应用分发，禁止静态链接 LGPL 组件。
- 每个组件保留原始 LICENSE/版权文本，随合规声明一同分发。
- 新增组件前先查许可证，命中黑名单直接拒（见 [dependency-governance.md](./dependency-governance.md)）。

## 3. 合规声明位置

- 应用内合规声明目录：`livehub-harmonyos/entry/src/main/resources/rawfile/license/`。
- 每个第三方组件一个文本文件（如 `FFmpeg-LGPL.txt`、`libmphoto-MIT.txt`），含：组件名、版本、许可证全文或链接、版权声明。
- 应用内提供"开源许可"入口展示这些文件（UI 侧负责，本文件只约定存放位置与内容要求）。

## 4. 维护流程

1. 引入/升级组件 → 在 §1 表登记（名称、用途、许可证、链接方式）。
2. 从实际源码/二进制中取 LICENSE 文件，核对许可证类型，替换"待核实"为确认状态。
3. 在 `rawfile/license/` 放入对应声明文件。
4. 跑 `scripts/deps-audit.*`，确认无黑名单命中（见 [dependency-governance.md](./dependency-governance.md)）。
5. 发版前复查本表，确保无"待核实"残留。

## 5. 常见坑

- **FFmpeg 误开 GPL 组件**：某些编解码器（如 x264）是 GPL，构建时必须 `--disable-gpl`，只保留 LGPL 组件。
- **静态链接 LGPL**：违反白名单条件；必须动态链接。
- **"待核实"直接忽略发版**：合规风险；发版前必须清零。
- **漏放声明文件**：只登记表格不够，`rawfile/license/` 必须有实际文本。
- **升级后没更新表**：版本/许可证可能变化，升级即复查。
