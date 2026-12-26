# 工程架构

LiveHub 采用三层架构，核心原则是**格式无损与正确性优先**：错误码和元数据在层间清晰交接，宁可拒绝转换也不输出损坏的动态照片。

## 分层与职责

```
livehub-harmonyos (ArkTS UI)
  │  PhotoViewPicker 选图、任务进度、结果展示、分享/导出
  │  NAPI 调用（原始 code 与数据透传）
  ▼
NAPI 桥接 (entry/src/main/cpp)
  │  napi_init / napi_detect / napi_convert / napi_bridge
  ▼
livehub-core (C++ 静态库)
  │  detectFormat → convertToGoogleMotionPhoto
  ▼
标准库与元数据写入（当前无第三方运行时依赖）
```

| 层 | 位置 | 职责 |
|----|------|------|
| 核心引擎 | `livehub-core/` | 格式检测、华为双框架末尾元数据解析、XMP-GCamera 写入、合并输出、错误码定义 |
| NAPI 桥接 | `livehub-harmonyos/entry/src/main/cpp/` | 暴露 `detectFormat` / `convertTo` 等接口，逐层透传 core 的 `ErrorCode` |
| ArkTS 应用 | `livehub-harmonyos/entry/src/main/ets/` | 选图、沙箱文件读写、批量转换与断点续传、进度/错误/结果页、分享导出 |

## 核心数据契约

- `include/livehub/types.h`：`MotionPhotoFormat`、`FileMode`、`FormatDetectionResult`（格式、文件模式、图片/视频路径、嵌入偏移与长度、华为双框架元数据）。
- `include/livehub/error_codes.h`：`enum ErrorCode` 是错误码单一来源，NAPI 与 ArkTS 只透传原始 `code`，见 [error-handling.md](../reference/error-handling.md)。
- `include/livehub/detector.h`：`detectFormat(imagePath, videoPath)` —— 有配套视频路径时按分离文件模式处理，否则尝试华为双框架嵌入格式检测，都不匹配判为 `STATIC_IMAGE`。
- `include/livehub/converter.h`：`convertToGoogleMotionPhoto(detection, outputPath)` —— 当前支持 `HUAWEI_SINGLE` 与 `HUAWEI_DUAL` 输入，输出嵌入文件模式的 Google Motion Photo（JPEG + 视频 + `XMP-GCamera` 元数据）；其他输入返回 `ERR_NOT_MOTION_PHOTO`。

## 当前实现范围

| 模块 | 已有实现 |
|------|---------|
| 检测 | 华为单框架（分离文件）、华为双框架（嵌入文件 + 末尾 `LIVE_xxxx` 等元数据），静态图片兜底 |
| 转换 | 华为单/双框架 → Google Motion Photo（嵌入文件模式） |
| 应用 | 照片选择、批量转换（并发 3、单批上限 50）、进度与断点续传、结果页与分享导出 |

其余厂商路径与 Apple MOV 输出仍属长期规划，见[支持格式矩阵](https://github.com/uilliu/livehub-docs/blob/main/docs/reference/supported-formats.md)与 [MVP 架构设计](./mvp-architecture-design.md)。

## 工程约定

- 所有构建、依赖审计与门禁脚本位于 `scripts/`，提供 `.sh` 与 `.ps1` 双入口；`scripts/gate.*` 是 PR 与发版前的统一门禁，见 [scripts.md](../reference/scripts.md)。
- 术语以[产品术语表 SSOT](https://github.com/uilliu/livehub-docs/blob/main/docs/reference/glossary.md) 为准，本仓库不另建术语表。
- 日志与错误码、依赖与许可证、提交与发版规范均集中在 `docs/reference/`，由 [docs/README.md](../README.md) 索引。
