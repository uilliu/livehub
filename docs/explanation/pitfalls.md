# 常见坑与难排查缺陷

沉淀跨阶段仍有指导意义的经验：格式术语歧义、平台能力边界、元数据写入限制、许可证与发版陷阱。规范正文以 `docs/reference/` 与 [产品术语表 SSOT](https://github.com/uilliu/livehub-docs/blob/main/docs/reference/glossary.md) 为准，本文只解释「为什么容易踩」与「如何避免」。

## 术语与格式认知

| 坑 | 为什么会错 | 正确做法 |
|----|-----------|---------|
| 把「分离文件模式」叫「双文件模式」、「嵌入文件模式」叫「单文件模式」 | 「双/单文件」描述的是物理文件个数，容易把嵌入视频误认为两个文件，或把配对图片+视频误认为一个文件 | 统一用**分离文件模式（Separate-File Mode）**与**嵌入文件模式（Embedded-File Mode）**，见术语表 SSOT |
| 用「华为 Live Photo」等混称 | 各厂商官方命名不同，混用会导致检测与输出规则对不上 | 中文「动态照片」作通用描述；Apple/小米「实况照片 / Live Photo」、华为「Moving Photo」、Google/Samsung「Motion Photo」，见术语表 SSOT |
| 凭文件名或推测断定小米实况照片结构 | 小米不同机型/设置可能采用分离或嵌入模式，早期调研仅基于公开信息 | 必须有真机样本实测（XMP 命名空间、偏移量、与 Google 兼容性）后再写「已支持」；未实测一律标注规划中，见[支持格式矩阵](https://github.com/uilliu/livehub-docs/blob/main/docs/reference/supported-formats.md) |
| 使用已废弃的 `MicroVideoOffset` / `MicroVideo` 定位嵌入视频 | 旧字段在新版 Android Motion Photo 1.0 规范中已废弃 | 优先 `GContainer:ItemLength`；如需兼容旧设备，显式标注兼容路径并测试 |

## 平台能力边界

| 坑 | 后果 | 正确做法 |
|----|------|---------|
| 假设 HarmonyOS 能直接输出 MOV | 媒体框架无 MOV 封装输出，Apple 方向直接卡死 | 走 FFmpeg LGPL 动态链接 remux，见 [MVP 架构设计](./mvp-architecture-design.md) |
| 把 MP4 当作 Apple Live Photo 视频 | iOS 不接受 MP4 格式的实况照片视频，转换后只能当静态图 | 必须输出 QuickTime MOV 容器并写入所需元数据（如 `hvc1` 视频标记、ContentIdentifier、Still Image Time） |
| 假设嵌入文件能直接保存到 HarmonyOS 媒体库 | `PhotoAccessHelper` 仅支持分离文件模式，调用会失败或产物不可见 | 嵌入格式写入应用沙箱后通过导出/分享交给用户，UI 明确提示 |
| 假设 HarmonyOS 可写入 MakerNotes | 系统无对应 API/SDK，写入方案落空 | 采用 XMP 替代方案，不承诺私有厂商字段写入 |
| 分离文件模式下只处理图片、忽略配对视频或 ContentIdentifier 匹配 | 相册只显示静态帧或错误配对 | 检测/转换时校验图片与视频配对关系及 `ContentIdentifier`；不匹配时拒绝转换并返回明确错误码 |

## 许可证与发版

| 坑 | 后果 | 正确做法 |
|----|------|---------|
| FFmpeg 编译时误开 GPL 编解码器（如 x264） | 违反白名单，阻断发版 | 保持 LGPL 构建、`--disable-gpl`、仅动态链接，见 [third-party-licenses.md](../reference/third-party-licenses.md) |
| 组件许可证「待核实」却直接发版 | 合规风险，且 `scripts/gate.* --release` 与发版阻断条件不放行 | 以实际引入版本的 LICENSE 逐字核实后更新清单与 `rawfile/license/` 声明 |
| 静态链接 LGPL 或引入 deprecated / 浮动版本依赖 | 构建不可复现或违反许可证条件 | 精确 pin 版本、LGPL 仅动态链接，跑 `scripts/deps-audit.*`，见 [dependency-governance.md](../reference/dependency-governance.md) |
| tag 已推送后才发现漏改 CHANGELOG、rc 直接转正、忘记合回 `develop`、打过程 tag 或 lightweight tag | 版本号失配、后续基线错乱 | 严格遵守 [versioning-and-release.md](../reference/versioning-and-release.md)，按其流程与禁止事项执行 |

## 工程实现与验证

| 坑 | 后果 | 正确做法 |
|----|------|---------|
| 各层自造错误码、`catch` 后返回通用失败 | 排障时无法定位真实失败点 | 错误码只认 `error_codes.h`，C++ → NAPI → ArkTS 逐层透传原始 `code`，禁止静默 catch，见 [error-handling.md](../reference/error-handling.md) |
| 日志打印完整路径、EXIF 个人信息或中文自由文本 | 泄露隐私，事件名不可检索 | 英文结构化 `domain.event` + `code=`，路径脱敏为文件名或 `<path>`，见 [logging.md](../reference/logging.md) |
| 把「门禁绿」当作功能已正确实现，或仅凭文档宣称已支持某格式 | 纸面交付，用户侧格式损坏或静默丢元数据 | 按 [AGENTS.md](../../AGENTS.md) 提供可复现验证证据与转换前后断言（格式识别、关键元数据、视频流完整性） |
| 在文档中写本机绝对路径或复制同一份规范 | 他人无法复现、规范打架 | 用仓库相对链接或 canonical HTTPS URL；SSOT 只维护一份，见 [docs/README.md](../README.md) |
