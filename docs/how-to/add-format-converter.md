# 新增厂商转换路径

本清单用于「在现有三层架构下新增一种输入格式识别或输入→输出转换路径」。它只给落点与验证顺序，不复制规范正文；规范以 `docs/reference/` 的 SSOT 为准。动手前先读 [AGENTS.md](../../AGENTS.md) 与 [工程架构](../explanation/architecture.md)。

## 1. 先确认前提与边界

- [ ] 在[支持格式矩阵](https://github.com/uilliu/livehub-docs/blob/main/docs/reference/supported-formats.md)与[常见坑](../explanation/pitfalls.md)中确认目标格式的文件模式（分离 / 嵌入）、平台能力限制与许可证约束；未实测的格式先标注「规划中」，不要把推测当事实。
- [ ] 术语与枚举命名符合[产品术语表 SSOT](https://github.com/uilliu/livehub-docs/blob/main/docs/reference/glossary.md)，不在工程文档另建术语表。
- [ ] 若需引入第三方编解码或元数据库，先按 [dependency-governance.md](../reference/dependency-governance.md) 与 [third-party-licenses.md](../reference/third-party-licenses.md) 评估白名单与链接方式（LGPL 仅动态链接，禁 GPL/AGPL）。

## 2. 在 `livehub-core` 落实现有契约

- [ ] `include/livehub/types.h`：必要时扩展 `MotionPhotoFormat` / `FileMode` / 检测结果结构，与术语表保持一致。
- [ ] 格式检测：在 `src/detector.cpp` 的检测分派中接入新检测器，填充 `FormatDetectionResult`（格式、文件模式、图片/视频路径或嵌入偏移与长度）；无法可靠识别时返回明确错误码，不猜测。
- [ ] 转换引擎：在 `include/livehub/converter.h` 与 `src/` 中新增转换实现；参考当前 `src/huawei_to_google.cpp`（华为单/双框架 → Google Motion Photo 的合并 + XMP-GCamera 写入）。宁可拒绝转换，也不输出损坏文件或静默丢元数据。
- [ ] 错误码：只改 [error_codes.h](../../livehub-core/include/livehub/error_codes.h) 的 `enum ErrorCode` 并同步 `errorCodeToString`，逐层透传原始 `code`，遵守 [error-handling.md](../reference/error-handling.md)。
- [ ] 日志：按 [logging.md](../reference/logging.md) 使用英文结构化消息、稳定 `domain.event`、ERROR 必带 `code=` 且路径脱敏。

## 3. 补齐测试与证据

- [ ] 在 `livehub-core/tests/` 添加检测、解析、转换前后断言测试（格式识别、关键元数据、视频流完整性）与失败码用例；测试名与输出要可复现。
- [ ] 按 [首次构建与测试](../tutorials/build-and-test.md) 跑 `scripts/gate.*` 全绿，并记录可复现证据；门禁绿不替代格式/元数据正确性断言。

## 4. 桥接与 UI 层

- [ ] NAPI 边界（`livehub-harmonyos/entry/src/main/cpp/`）：透传 core 的原始 `code` 与数据，不自造或替换错误码；新增接口与 `napi_init.cpp` 注册保持一致。
- [ ] ArkTS（`livehub-harmonyos/entry/src/main/ets/`）：通过 `LiveHubNative.ets` 调用；用户可见文案走本地化资源，错误日志统一走 `Logger.ets`，禁止页面直接调 `hilog`。
- [ ] 输出类型为嵌入文件模式时，确认保存/导出路径符合 HarmonyOS `PhotoAccessHelper` 能力边界（见 [MVP 架构设计](../explanation/mvp-architecture-design.md) 与 [常见坑](../explanation/pitfalls.md)）。

## 5. 文档与提交

- [ ] 产品侧若支持状态变化，更新 livehub-docs 的 [supported-formats.md](https://github.com/uilliu/livehub-docs/blob/main/docs/reference/supported-formats.md)（单一权威），本仓库不复制矩阵；工程侧只更新必要的架构/坑点解释。
- [ ] 按 [CONTRIBUTING.md](../../CONTRIBUTING.md) 建 worktree、逐个暂存、写英文 Conventional Commits（见 [commit-conventions.md](../reference/commit-conventions.md)）、提 PR 并跑 `scripts/gate.*`。
