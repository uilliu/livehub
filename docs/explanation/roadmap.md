# 长期方向规划（工程视角）

产品需求与能力演进的**唯一权威（SSOT）**是 [livehub-docs 长期需求规划](https://github.com/uilliu/livehub-docs/blob/main/docs/explanation/roadmap.md)，本文不复述其里程碑与功能清单，也不维护日期型阶段状态表。

从工程角度看，后续演进围绕三条长期主线：

1. **扩展转换矩阵**：在 `livehub-core` 的检测与转换契约上逐步覆盖更多厂商方案，每新增一条路径都须有真机样本与转换前后断言，遵守[新增厂商转换路径](../how-to/add-format-converter.md)与[支持格式矩阵](https://github.com/uilliu/livehub-docs/blob/main/docs/reference/supported-formats.md)。
2. **保持跨平台核心可移植**：`livehub-core` 与平台桥接（NAPI / 后续其他平台）解耦，错误码与元数据契约稳定；HarmonyOS 首发，其他平台在核心能力验证后再扩展。
3. **正确性与合规先行**：格式无损与明确失败优先于「支持更多路径」；第三方依赖严守 [dependency-governance.md](../reference/dependency-governance.md) 与 [third-party-licenses.md](../reference/third-party-licenses.md)，许可证未核实不进入发版。

阶段性任务与实现计划不作为长期文档维护，历史技术结论见 [MVP 架构设计](./mvp-architecture-design.md) 与 [常见坑](./pitfalls.md)。
