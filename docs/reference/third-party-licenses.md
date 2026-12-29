> 单源真理：本文件是 LiveHub 第三方组件与许可证清单的唯一权威来源，其他文档只引用不复述。

# 第三方许可证

一句话定位：所有第三方组件必须落在**许可证白名单**内（LGPL 仅动态链接 / MIT / BSD / Apache-2.0），**禁止 GPL/AGPL**；合规声明放在应用 `rawfile/license/`；不确定的项**诚实标注"待核实"**，不得臆断。

> 白名单与审计规则见 [dependency-governance.md](./dependency-governance.md)；本清单是其合规落地。

## 1. 组件清单

当前仅登记**已确定许可证且已纳入合规计划**的组件；尚未引入代码的候选依赖见下方「规划中依赖」。

| 组件 | 用途 | 许可证 | 链接方式 | 状态 |
|------|------|--------|---------|------|
| **FFmpeg** | 音视频解码/转码（core，Apple MOV remux） | LGPL-2.1+ | **动态链接**（`.so`） | 已确认（规划接入；须保持 LGPL 构建、禁用 GPL 组件、保留替换库能力） |

### 规划中依赖（尚未引入代码，不参与当前发版审计）

以下组件仅在架构设计中作为候选，当前源码与构建配置**未引入**，因此不列入上表；引入前必须按 §4 逐项核对实际版本 LICENSE、精确 pin 版本、补齐 `rawfile/license/` 声明后再加入上表：

- **libmphoto**：华为 Moving Photo 元数据读写；候选 MIT，以实际引入版本 LICENSE 为准。
- **Adobe XMP Toolkit (XMPCore)**：XMP 元数据解析/写入；候选 BSD-3-Clause，需确认具体版本与随包 LICENSE 文件。
- **libexpat**：XML 解析（XMP 依赖）；候选 MIT，随实际 XMP 依赖引入时一并核实。

> 当前 `livehub-core` 的 XMP 写入由 `src/xmp_writer.cpp` 自行生成 XML 字符串，未链接上述第三方库；首版不包含这些依赖。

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
2. 从实际源码/二进制中取 LICENSE 文件，逐字核对许可证类型与版本；未确认前保持在「规划中依赖」，不得登记到 §1 表或引入构建。
3. 在 `rawfile/license/` 放入对应声明文件。
4. 跑 `scripts/deps-audit.*`，确认无黑名单命中（见 [dependency-governance.md](./dependency-governance.md)）。
5. 发版前复查本表，确保无"待核实"或"已规划未核实"项混入已引入组件清单。

## 5. 常见坑

- **FFmpeg 误开 GPL 组件**：某些编解码器（如 x264）是 GPL，构建时必须 `--disable-gpl`，只保留 LGPL 组件。
- **静态链接 LGPL**：违反白名单条件；必须动态链接。
- **"待核实"直接忽略发版**：合规风险；发版前必须清零。
- **漏放声明文件**：只登记表格不够，`rawfile/license/` 必须有实际文本。
- **升级后没更新表**：版本/许可证可能变化，升级即复查。
