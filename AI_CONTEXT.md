# LiveHub 仓库索引

> **版本**：1.0
> **更新日期**：2026-05-20
> **作用**：仓库级索引入口，快速定位项目资源

---

## 一、项目概览

### 1.1 基本信息

| 项目属性 | 值 |
|---------|---|
| **项目名称** | LiveHub - 动态照片转换工具 |
| **当前版本** | v1.0 MVP开发阶段 |
| **目标平台** | HarmonyOS（首发）、Android/iOS/Web（后续） |
| **核心功能** | 跨厂商动态照片格式转换 |

### 1.2 快速导航

| 导航目标 | 文档路径 | 说明 |
|---------|---------|------|
| **需求规格** | docs/1_product/spec.md | 产品需求规格说明书 |
| **任务清单** | docs/1_product/tasks.md | 任务追踪与进度 |
| **路线图** | docs/1_product/roadmap.md | 里程碑规划 |
| **术语表** | docs/0_meta/glossary.md | 统一术语定义 |
| **架构设计** | docs/0_meta/architecture.md | 项目架构规划 |
| **MVP架构** | docs/superpowers/specs/017-mvp-architecture-design.md | MVP技术架构 |
| **开发指令** | CLAUDE.md | Claude Code行为准则 |

---

## 二、文档架构索引

### 2.1 元级定义（docs/0_meta/）

| 文档 | 路径 | 内容摘要 | 状态 |
|------|------|---------|------|
| **architecture.md** | docs/0_meta/architecture.md | 项目目录结构、工程架构、构建配置 | ✅ 已完成 |
| **glossary.md** | docs/0_meta/glossary.md | 统一术语表、厂商命名规范 | ✅ 已完成 |
| **doc_arch.md** | docs/0_meta/doc_arch.md | 文档目录结构示例 | ✅ 已完成 |
| **vision.md** | docs/0_meta/vision.md | 愿景&目标 | ⏳ 待创建 |

### 2.2 产品与项目管理（docs/1_product/）

| 文档 | 路径 | 内容摘要 | 状态 |
|------|------|---------|------|
| **spec.md** | docs/1_product/spec.md | 产品需求规格说明书 | ✅ 已完成 |
| **tasks.md** | docs/1_product/tasks.md | 任务清单、进度追踪 | ✅ 已完成 |
| **roadmap.md** | docs/1_product/roadmap.md | 里程碑规划、版本规划 | ✅ 已完成 |
| **releases/** | docs/1_product/releases/ | 发布说明 | ⏳ 待创建 |

### 2.3 设计产出（docs/2_design/）

| 文档 | 路径 | 内容摘要 | 状态 |
|------|------|---------|------|
| **domain/event-storming.md** | docs/2_design/domain/event-storming.md | 事件风暴记录 | ⏳ 待创建 |
| **domain/aggregates.md** | docs/2_design/domain/aggregates.md | 聚合设计说明 | ⏳ 待创建 |
| **ui/ui-design.md** | docs/2_design/ui/ui-design.md | UI设计文档 | ⏳ 待创建 |
| **ui/wireframes/** | docs/2_design/ui/wireframes/ | 原型图目录 | ⏳ 待创建 |
| **security/security-design.md** | docs/2_design/security/security-design.md | 安全设计文档 | ⏳ 待创建 |

### 2.4 开发规约（docs/3_development/）

| 文档 | 路径 | 内容摘要 | 状态 |
|------|------|---------|------|
| **coding-conventions.md** | docs/3_development/coding-conventions.md | 编码规范 | ⏳ 待创建 |
| **tdd-guide.md** | docs/3_development/tdd-guide.md | TDD流程说明 | ⏳ 待创建 |
| **api-reference.md** | docs/3_development/api-reference.md | API参考文档 | ⏳ 待创建 |
| **troubleshooting.md** | docs/3_development/troubleshooting.md | 问题排查指南 | ⏳ 待创建 |

### 2.5 技术调研报告（docs/research/）

| 报告编号 | 主题 | 关键内容 | 状态 |
|---------|------|---------|------|
| **002** | 格式规格调研 | 分离/嵌入模式、各厂商格式对比 | ✅ 已完成 |
| **003** | 调研审阅综合 | 技术可行性审阅、验证事项 | ✅ 已完成 |
| **004** | DNG格式 | DNG嵌入视频方案 | ✅ 已完成 |
| **005** | 第三方SDK | ExifTool、libmphoto、XMP Toolkit | ✅ 已完成 |
| **006** | 第三方应用适配 | 抖音、快手、剪映等适配案例 | ✅ 已完成 |
| **008** | FFmpeg集成 | LGPL配置、remux实现 | ✅ 已完成 |
| **009** | 小米格式验证 | 小米格式验证方案 | ✅ 已完成 |
| **011** | iOS MP4兼容 | iOS不接受MP4实况照片 | ✅ 已完成 |
| **012** | XMP替代方案 | MakerNotes不可写的替代方案 | ✅ 已完成 |
| **013** | Android Motion Photo规范 | GContainer新规范 | ✅ 已完成 |
| **015** | Apple Live Photo规格 | MOV元数据要求、hvc1标签 | ✅ 已完成 |
| **016** | 开源工具参考 | MotionPhotoMuxer等工具 | ✅ 已完成 |
| **018** | HarmonyOS MovingPhoto API | API能力、SDK分层 | ✅ 已完成 |
| **019** | HarmonyOS华为分享API | 华为分享机制 | ✅ 已完成 |
| **020** | EMUI MovingPhoto API | 双框架API能力 | ✅ 已完成 |
| **021** | EMUI华为分享API | 华为分享机制 | ✅ 已完成 |
| **022** | EMUI动态照片格式 | 双框架存储结构、末尾元数据 | ✅ 已完成 |
| **023** | HarmonyOS动态照片格式 | 单框架存储结构、URI映射 | ✅ 已完成 |
| **024** | 双单框架兼容性 | 转换机制、数据库对比 | ✅ 已完成 |
| **025** | 华为小米兼容性 | 华为小米格式对比 | ✅ 已完成 |
| **026** | HarmonyOS Native开发可行性 | MOV支持、EXIF/XMP能力、NAPI集成 | ✅ 已完成 |
| **027** | HarmonyOS Native P0验证 | P0验证事项清单 | ✅ 已完成 |
| **029** | 华为Apple兼容性 | iOS动态照片克隆机制 | ✅ 已完成 |
| **030** | CinemagraphInfo结构 | 微动瞬间数据结构 | ✅ 已完成 |
| **031** | 东湖LivePhoto识别 | 东湖容器化存储识别机制 | ✅ 已完成 |

### 2.6 设计文档（docs/2_design/）

| 文档编号 | 主题 | 关键内容 | 状态 |
|---------|------|---------|------|
| **017** | MVP架构设计 | 技术架构、转换流程、风险缓解 | ✅ 已完成 |

### 2.7 开发规范文档（docs/3_development/）

| 文档编号 | 主题 | 关键内容 | 状态 |
|---------|------|---------|------|
| **032** | 元数据结构指南 | EXIF/XMP结构、厂商字段协议 | ✅ 已完成 |
| **version-control-guide.md** | 版本控制指南 | Git配置、提交规范、分支策略 | ✅ 已完成 |

---

## 三、工程架构索引

### 3.1 模块结构

| 模块 | 路径 | 职责 | 状态 |
|------|------|------|------|
| **livehub-core** | livehub-core/ | 跨平台核心模块（Native C++） | ⏳ 待创建 |
| **livehub-harmonyos** | livehub-harmonyos/ | 鸿蒙版应用 | ⏳ 待创建 |
| **livehub-android** | livehub-android/ | Android版应用（可选） | ⏳ 待创建 |
| **livehub-ios** | livehub-ios/ | iOS版应用（可选） | ⏳ 待创建 |
| **livehub-web** | livehub-web/ | Web版工具（可选） | ⏳ 待创建 |

### 3.2 livehub-core目录结构（规划）

```
livehub-core/
├── CMakeLists.txt                  # CMake构建配置
├── include/                        # 公共头文件
│   ├── livehub/                    # LiveHub公共API
│   │   ├── format_detector.h      # 格式检测接口
│   │   ├── converter.h            # 转换接口
│   │   ├── metadata.h             # 元数据接口
│   │   ├── types.h                # 类型定义
│   │   └── error_codes.h          # 错误码定义
│   ├── ffmpeg/                    # FFmpeg封装头文件
│   └── libmphoto/                 # libmphoto封装头文件
├── src/                            # 源代码实现
│   ├── detector/                   # 格式检测模块
│   ├── converter/                  # 格式转换模块
│   ├── metadata/                   # 元数据处理模块
│   ├── ffmpeg/                     # FFmpeg封装
│   └── libmphoto/                  # libmphoto封装
├── libs/                           # 第三方库预编译
├── tests/                          # 单元测试
├── third_party/                    # 第三方库源码
└── README.md                       # 核心模块说明
```

### 3.3 livehub-harmonyos目录结构（规划）

```
livehub-harmonyos/
├── entry/                          # 主模块
│   ├── src/main/ets/               # ArkTS源码
│   │   ├── pages/                  # 页面
│   │   ├── components/             # 组件
│   │   ├── services/               # 服务
│   │   ├── models/                 # 数据模型
│   │   ├── utils/                  # 工具类
│   │   └── native/                 # Native模块封装
│   ├── src/main/cpp/               # Native C++源码
│   ├── src/main/resources/         # 资源文件
│   └── module.json5                # 模块配置
├── AppScope/                       # 应用全局配置
├── build-profile.json5             # 构建配置
└── oh-package.json5                # 包配置
```

---

## 四、关键决策索引

### 4.1 技术决策

| 决策ID | 决策内容 | 决策依据 | 影响范围 | 文档位置 |
|-------|---------|---------|---------|---------|
| D001 | 使用FFmpeg LGPL解决MOV输出问题 | HarmonyOS不支持MOV输出 | 华为→Apple转换 | 017-mvp-architecture-design.md |
| D002 | 使用libmphoto处理Google/Samsung格式 | Google/Samsung格式兼容性好 | Google/Samsung输入输出 | 017-mvp-architecture-design.md |
| D003 | 使用XMP替代MakerNotes写入 | MakerNotes不可写 | 华为格式输出 | 012-xmp-alternative.md |
| D004 | 优先GContainer:ItemLength定位视频 | MicroVideoOffset已废弃 | Google格式提取 | 013-android-motion-photo-spec.md |
| D005 | 使用双输出兜底方案 | 原生格式可能失败 | 所有转换路径 | 017-mvp-architecture-design.md |

### 4.2 架构决策

| 决策ID | 决策内容 | 决策依据 | 影响范围 | 文档位置 |
|-------|---------|---------|---------|---------|
| A001 | 采用跨平台核心模块架构 | 多平台共享核心逻辑 | 全平台 | architecture.md |
| A002 | HarmonyOS首发MVP | HarmonyOS API调研充分 | MVP范围 | roadmap.md |
| A003 | 采用NAPI桥接Native模块 | 性能需求、元数据处理能力 | HarmonyOS应用 | 026-harmonyos-native-movingphoto-feasibility.md |

---

## 五、验证事项索引

### 5.1 P0验证事项

| 验证ID | 验证项 | 状态 | 阻塞任务 | 验证方法 | 文档位置 |
|-------|-------|------|---------|---------|---------|
| V001 | 小米格式实测 | ⏳ 待用户提供文件 | T014, T020 | ExifTool分析 | tasks.md |
| V002 | MakerNotes写入能力 | ⏳ 待真机测试 | T031 | HarmonyOS Native API | tasks.md |
| V003 | libmphoto协议确认 | ⏳ 待确认 | T004 | GitHub LICENSE | tasks.md |
| V004 | HEVC MOV在iOS识别 | ⏳ 待真机验证 | T025, T026 | iPhone真机测试 | tasks.md |

### 5.2 验证事项追踪

| 验证事项 | 当前状态 | 最新进展 | 下一步 |
|---------|---------|---------|-------|
| 小米格式实测 | ⏳ 待用户提供文件 | 已准备ExifTool分析流程 | 等待用户提供小米实况照片文件 |
| MakerNotes写入 | ⏳ 待真机测试 | XMP替代方案已规划 | 真机测试或直接采用XMP替代 |
| libmphoto协议 | ⏳ 待确认 | 预期为MIT协议 | GitHub LICENSE文件查看 |
| HEVC MOV识别 | ⏳ 待验证 | `-tag:v hvc1`参数已确定 | iPhone真机播放验证 |

---

## 六、术语快速查询

### 6.1 核心术语

| 中文术语 | 英文术语 | 适用厂商 | 文档位置 |
|---------|---------|---------|---------|
| 实况照片 | Live Photo | Apple、小米 | glossary.md |
| 动态照片 | Motion Photo | Google、Samsung | glossary.md |
| 动态照片 | Moving Photo | 华为 | glossary.md |
| 分离文件模式 | Separate-File Mode | Apple、华为、小米 | glossary.md |
| 嵌入文件模式 | Embedded-File Mode | Google、Samsung、小米 | glossary.md |
| 内容标识符 | Content Identifier | Apple、华为 | glossary.md |
| 静态帧时间 | Still Image Time | Apple | glossary.md |

### 6.2 厂商命名对照

| 厂商 | 中文名称 | 英文名称 | 系统名称 | 文档位置 |
|------|---------|---------|---------|---------|
| Apple | 苹果 | Apple | iOS | glossary.md |
| 华为 | 华为 | Huawei | EMUI/HarmonyOS | glossary.md |
| 小米 | 小米 | Xiaomi | MIUI/HyperOS | glossary.md |
| Google | 谷歌 | Google | Android | glossary.md |
| Samsung | 三星 | Samsung | Android (OneUI) | glossary.md |

---

## 七、快速启动指南

### 7.1 新成员快速上手

**Step 1: 阅读核心文档**
1. CLAUDE.md（开发指令）
2. docs/0_meta/glossary.md（术语表）
3. docs/1_product/spec.md（需求规格）
4. docs/0_meta/architecture.md（架构设计）

**Step 2: 理解技术背景**
1. docs/superpowers/specs/017-mvp-architecture-design.md（MVP架构）
2. docs/superpowers/specs/022-emui-movingphoto-format.md（华为格式）
3. docs/superpowers/specs/023-harmonyos-movingphoto-format.md（HarmonyOS格式）

**Step 3: 查看任务清单**
1. docs/1_product/tasks.md（任务追踪）
2. docs/1_product/roadmap.md（里程碑规划）

### 7.2 开发任务启动

**Step 1: 查看tasks.md找到待执行任务**
**Step 2: 检查任务依赖和阻塞项**
**Step 3: 阅读相关技术调研报告**
**Step 4: 按architecture.md创建目录结构**
**Step 5: 实现功能并编写单元测试**

---

## 八、更新记录

| 更新日期 | 更新内容 | 更新人 |
|---------|---------|-------|
| 2026-05-20 | 创建AI_CONTEXT.md索引 | Claude Code |
| 2026-05-20 | 创建spec.md、tasks.md、roadmap.md | Claude Code |

---

*仓库索引 v1.0*
*2026-05-20*