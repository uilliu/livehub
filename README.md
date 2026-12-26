# LiveHub

LiveHub 是一个动态照片（Live Photo）跨厂商格式转换应用：在 Google Motion Photo、Apple Live Photo、Huawei Moving Photo、Xiaomi、OPPO 等厂商方案之间互相转换，打破跨品牌分享隔阂。HarmonyOS 首发，架构为 `livehub-core`（C++ 引擎）+ NAPI 桥接 + `livehub-harmonyos`（ArkTS UI）。

格式无损与正确性是硬目标——宁可拒绝转换并返回明确错误码，也不输出损坏的动态照片或静默丢失元数据。

## 按身份路由

| 你是 | 从这里开始 | 能得到什么 |
|------|-----------|-----------|
| **产品用户** | [livehub-docs 用户文档](https://github.com/uilliu/livehub-docs/blob/main/README.md) | LiveHub 是什么、支持哪些格式、怎么使用、常见问题 |
| **社区开发者（人类 / AI）** | [CONTRIBUTING.md](CONTRIBUTING.md) | 环境准备、分支与 worktree、构建门禁、PR 流程与文档同步 |
| **Coding Agent（子 agent）** | [AGENTS.md](AGENTS.md) | 最小上下文开工：架构契约、硬约束、命令表、按需深入路由 |
| **维护工程文档** | [docs/README.md](docs/README.md) | Diátaxis 四象限索引与工程规范 SSOT 清单 |

## 仓库速览

| 路径 | 职责 |
|------|------|
| `livehub-core/` | 跨平台 C++ 核心：格式检测、元数据读写、转换 |
| `livehub-harmonyos/` | HarmonyOS 应用（ArkTS UI + NAPI 桥接）与共享贡献副本 |
| `docs/` | 工程文档（构建教学、操作清单、规范 SSOT、架构解释） |
| `scripts/` | 跨平台 `.sh` / `.ps1` 构建、审计与统一门禁脚本 |

产品说明、用户操作指引、术语表与格式调研归档统一维护在 [livehub-docs](https://github.com/uilliu/livehub-docs/blob/main/README.md)；术语以[产品术语表 SSOT](https://github.com/uilliu/livehub-docs/blob/main/docs/reference/glossary.md) 为准，本仓库不另建术语表。

## 当前实现边界

`livehub-core` 已实现华为单框架/双框架动态照片识别，以及华为 → Google Motion Photo（嵌入文件模式，XMP-GCamera）转换；其余厂商转换路径仍在规划中，以[支持格式矩阵](https://github.com/uilliu/livehub-docs/blob/main/docs/reference/supported-formats.md)为准，不要将规划能力当成已实现能力。
