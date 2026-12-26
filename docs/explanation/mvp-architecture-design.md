# MVP 架构设计：长期决策与风险

本文提炼自早期 MVP 架构设计，只保留**长期有效的技术决策与风险缓解**；阶段性推进记录、任务清单与日期型状态表不在此维护。术语见[产品术语表 SSOT](https://github.com/uilliu/livehub-docs/blob/main/docs/reference/glossary.md)，格式原理见[各厂商动态照片格式原理](https://github.com/uilliu/livehub-docs/blob/main/docs/explanation/format-models.md)，当前实现范围见[工程架构](./architecture.md)。

## 核心设计取舍

1. **按目标设备选择输出模式**：不同厂商相册只完整识别自家动态照片方案，因此转换必须面向目标设备生成对应格式，而不是输出一种「通用」格式了事。
   - 分离文件模式（HarmonyOS NEXT 单框架、Apple）：图片与视频为两个物理文件，可通过 HarmonyOS `PhotoAccessHelper` 创建 `MOVING_PHOTO`（`subtype = 3`）并直接入媒体库。
   - 嵌入文件模式（EMUI / HarmonyOS 4 双框架、小米、Google、Samsung）：视频附在图片文件末尾；HarmonyOS API 不支持将嵌入文件保存到媒体库，须写入应用沙箱后通过导出/分享交给用户。
2. **MOV 输出依赖 FFmpeg（LGPL 动态链接）**：HarmonyOS 媒体能力不提供 MOV 封装输出，而 iOS Live Photo 视频部分要求 QuickTime MOV（不接受 MP4）；输出 Apple 方案时需 MP4 → MOV remux（视频标记 `hvc1`）。具体许可证与审计约束见 [dependency-governance.md](../reference/dependency-governance.md) 与 [third-party-licenses.md](../reference/third-party-licenses.md)。
3. **标准 XMP 优先于厂商私有 MakerNotes**：HarmonyOS 无 MakerNotes 写入能力，且 `MicroVideoOffset` 已废弃；嵌入文件优先使用 `XMP-GCamera` 与 Android Motion Photo 1.0 的 `GContainer:ItemLength` 定位视频。
4. **输出策略可手动覆盖**：目标设备自动检测可能不准，应允许用户显式选择输出格式，并在无法可靠保证正确性时拒绝转换（见 [error-handling.md](../reference/error-handling.md)）。

## 关键格式锚点

### 华为双框架末尾元数据

单一 JPG 文件尾部依次为：视频数据之后的可选 `CinemagraphInfo`（版本号以 `_c` 结尾时存在，前 4 字节为长度）、`Version & Frame Num`（20 字节，如 `v3_f31_c`）、`Sight tremble metadata`（20 字节，微动瞬间时间范围）、`Video info metadata`（末尾 20 字节，`LIVE_xxxx` 表示视频长度）。双框架 → Google 转换时先解析末尾元数据定位图片与视频区间，再重新封装并写入 `XMP-GCamera`；当前实现见 `livehub-core/src/huawei_dual_parser.cpp` 与 `huawei_to_google.cpp`。

### 平台能力矩阵（长期约束）

| 能力 | 结论 | 设计影响 |
|------|------|---------|
| HarmonyOS 保存分离文件动态照片到媒体库 | 支持（`PhotoAccessHelper`） | 华为单框架、Apple 方向可走媒体库 API |
| HarmonyOS 保存嵌入文件到媒体库 | 不支持 | 嵌入格式必须走沙箱 + 导出/分享 |
| HarmonyOS 原生 MOV 封装输出 | 不支持 | 输出 Apple 方案需 FFmpeg LGPL 动态链接 |
| iOS 接受 MP4 作为 Live Photo 视频 | 不支持 | 必须 MOV 容器 + QuickTime 元数据 |
| HarmonyOS MakerNotes 写入 | 不支持 | 用 XMP 替代，不臆造写入能力 |

## 风险与缓解

| 风险 | 影响 | 缓解方向 |
|------|------|---------|
| 嵌入文件无法入媒体库 | 小米/华为双框架/Google 输出需用户主动导出 | 明确提示导出路径，提供分享入口，不谎称已入相册 |
| 华为双框架末尾元数据因机型/版本差异而不匹配 | 解析失败导致视频丢失或截断 | 严格校验偏移与边界，失败返回 `ERR_TAIL_METADATA_INVALID` / `ERR_CONVERT_FAILED`，附真机样本测试 |
| 微动瞬间（CinemagraphInfo）等效果数据丢失 | 目标相册动态效果降级 | 解析 `_c` 标记与长度字段，转换时尽量保留；无法保留时诚实告知 |
| FFmpeg 编解码器许可证越界 | 误引入 GPL 组件阻断发版 | 仅 LGPL 构建、动态链接，跑 `scripts/deps-audit.*`，见 [third-party-licenses.md](../reference/third-party-licenses.md) |
| 目标设备检测不准 | 生成目标相册不识别的格式 | 提供手动选择输出格式；失败返回明确错误码而非静默降级 |
| 第三方组件许可证「待核实」 | 合规风险，阻断发版 | 发版前逐项以实际 LICENSE 核实，见 [常见坑](./pitfalls.md) |

原始技术调研已归档为史料，索引见 [livehub-docs 归档调研](https://github.com/uilliu/livehub-docs/blob/main/docs/archive/research/README.md)；归档不维护，长期结论以上述设计与[支持格式矩阵](https://github.com/uilliu/livehub-docs/blob/main/docs/reference/supported-formats.md)为准。
