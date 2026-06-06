# LiveHub 任务清单

> **版本**：2.0
> **更新日期**：2026-06-02
> **状态**：基于 Brainstorming 会议更新
> **基于文档**：028-mvp-phase1-design.md

---

## 一、任务状态说明

| 状态图标 | 含义 |
|---------|------|
| ⏳ | 待启动 |
| 🔄 | 进行中 |
| ✅ | 已完成 |
| ❌ | 已取消 |
| ⚠️ | 有风险/阻塞 |

---

## 二、MVP Phase 1 任务分解

### 2.1 M1: 项目骨架（Week 1，第 1-5 天）

#### 2.1.1 livehub-core 目录结构

| 任务ID | 任务描述 | 负责模块 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|---------|------|------|--------|
| M1-T1 | 创建 livehub-core 目录结构 | livehub-core | 0.5天 | ✅ | - | 目录结构、README.md |
| M1-T3 | 配置 livehub-core CMakeLists.txt | livehub-core | 0.5天 | ✅ | T1 | CMakeLists.txt |
| M1-T5 | 实现错误码体系 (error_codes.h, error.h) | livehub-core/include | 0.5天 | ✅ | T1 | error_codes.h, error.h |
| M1-T6 | 实现类型定义 (types.h) | livehub-core/include | 0.5天 | ✅ | T1 | types.h |
| M1-T8 | 创建跨平台构建脚本 | livehub-core/scripts | 1天 | ✅ | T1 | *.py, *.sh, *.ps1 |
| M1-T9 | 创建 GitHub CI 配置 | .github | 0.5天 | ✅ | T8 | workflows/*.yml |
| M1-T10 | 创建测试框架配置 | livehub-core/tests | 0.5天 | ✅ | T1, T3 | tests/CMakeLists.txt |

#### 2.1.2 HarmonyOS 项目初始化

| 任务ID | 任务描述 | 负责模块 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|---------|------|------|--------|
| M1-T2 | 创建 livehub-harmonyos 项目 | livehub-harmonyos | 1天 | ✅ | - | DevEco Studio 项目、module.json5 |
| M1-T4 | 配置 Native 模块 CMakeLists.txt | livehub-harmonyos/entry/cpp | 0.5天 | ✅ | T2, T3 | entry/CMakeLists.txt |
| M1-T7 | 创建 NAPI 模块骨架 | livehub-harmonyos/entry/cpp | 1天 | ✅ | T2, T4 | napi_init.cpp, napi_bridge.cpp |

#### M1 验收标准

- [ ] livehub-core 目录结构完整
- [ ] HarmonyOS 项目可在 DevEco Studio 编译（空项目）
- [ ] CMake 配置正确，Native 模块可链接
- [ ] 错误码和类型定义完整
- [ ] NAPI 模块可调用（返回 mock 数据）
- [ ] 构建脚本三平台可运行
- [ ] GitHub CI 可触发构建

---

### 2.2 M2: 格式检测引擎（Week 1-2，第 6-10 天）

#### 2.2.1 华为双框架解析

| 任务ID | 任务描述 | 负责模块 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|---------|------|------|--------|
| M2-T1 | 实现 HuaweiDualParser（末尾元数据解析） | livehub-core/src | 1天 | ✅ | M1-T6 | huawei_dual_parser.cpp/h |
| M2-T2 | 编写 HuaweiDualParser 单元测试 | livehub-core/tests | 0.5天 | ✅ | T1 | test_huawei_dual_parser.cpp |

#### 2.2.2 格式检测引擎

| 任务ID | 任务描述 | 负责模块 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|---------|------|------|--------|
| M2-T3 | 实现 FormatDetector 主引擎 | livehub-core/src | 0.5天 | ✅ | T1, M1-T6 | detector.cpp/h |
| M2-T4 | 实现华为单框架检测逻辑 | livehub-core/src | 0.5天 | ✅ | T3 | huawei_single_detector.cpp |
| M2-T5 | 实现华为双框架检测逻辑 | livehub-core/src | 0.5天 | ✅ | T1, T3 | huawei_dual_detector.cpp |
| M2-T6 | 编写 FormatDetector 单元测试 | livehub-core/tests | 1天 | ✅ | T3, T4, T5 | test_detector.cpp |

#### 2.2.3 测试数据

| 任务ID | 任务描述 | 负责模块 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|---------|------|------|--------|
| M2-T7 | 实现测试数据生成器 | livehub-core/tests | 0.5天 | ⏳ | T2 | test_data_generator.cpp |
| M2-T8 | 生成测试数据集 | livehub-core/tests/test_data | 0.5天 | ⏳ | T7 | *.jpg, *.mp4 |

#### 2.2.4 NAPI 接口

| 任务ID | 任务描述 | 负责模块 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|---------|------|------|--------|
| M2-T9 | 实现 NAPI detectFormat 接口 | livehub-harmonyos/entry/cpp | 0.5天 | ✅ | T3, M1-T7 | napi_detect.cpp |
| M2-T10 | 编写 NAPI detectFormat 测试 | livehub-core/tests | 0.5天 | ⏳ | T9 | test_napi_detect.cpp |
| M2-T11 | ArkTS LiveHubNative.ets 封装 | livehub-harmonyos/ets/native | 0.5天 | ✅ | T9, M1-T7 | LiveHubNative.ets |
| M2-T12 | 模拟器格式检测验证 | 测试 | 0.5天 | ⏳ | T11 | 测试报告 |

#### M2 验收标准

- [ ] HuaweiDualParser 正确解析 v1-v7 各版本末尾元数据
- [ ] FormatDetector 正确识别华为单/双框架格式
- [ ] 单元测试覆盖率 ≥ 90%
- [ ] NAPI detectFormat 接口可调用
- [ ] 测试数据集覆盖正常、边界、异常场景
- [ ] 模拟器验证通过

---

### 2.3 M3: 转换引擎（Week 2-3，第 11-15 天）

#### 2.3.1 文件操作工具

| 任务ID | 任务描述 | 负责模块 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|---------|------|------|--------|
| M3-T1 | 实现文件操作工具 (file_utils) | livehub-core/src | 0.5天 | ✅ | M1-T6 | file_utils.cpp/h |
| M3-T2 | 编写文件操作工具测试 | livehub-core/tests | 0.5天 | ✅ | T1 | test_file_utils.cpp |

#### 2.3.2 XMP 写入

| 任务ID | 任务描述 | 负责模块 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|---------|------|------|--------|
| M3-T3 | 实现 XmpWriter（GCamera 命名空间） | livehub-core/src | 1天 | ✅ | T1 | xmp_writer.cpp/h |
| M3-T4 | 编写 XmpWriter 单元测试 | livehub-core/tests | 1天 | ✅ | T3 | test_xmp_writer.cpp |

#### 2.3.3 转换引擎

| 任务ID | 任务描述 | 负责模块 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|---------|------|------|--------|
| M3-T5 | 实现 Converter 主引擎 | livehub-core/src | 0.5天 | ✅ | M2-T3, T1 | converter.cpp/h |
| M3-T6 | 实现华为单框架→Google转换 | livehub-core/src | 0.5天 | ✅ | T5, T3 | huawei_to_google.cpp |
| M3-T7 | 实现华为双框架→Google转换 | livehub-core/src | 1天 | ✅ | T5, T3, M2-T1 | huawei_dual_to_google.cpp |
| M3-T8 | 编写 Converter 单元测试 | livehub-core/tests | 1天 | ✅ | T5, T6, T7 | test_converter.cpp |

#### 2.3.4 NAPI 接口与性能测试

| 任务ID | 任务描述 | 负责模块 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|---------|------|------|--------|
| M3-T9 | 实现 NAPI convertTo 接口 | livehub-harmonyos/entry/cpp | 0.5天 | ✅ | T5, M1-T7 | napi_convert.cpp |
| M3-T10 | 编写 NAPI convertTo 测试 | livehub-core/tests | 0.5天 | ⏳ | T9 | test_napi_convert.cpp |
| M3-T11 | 实现性能测试框架 | livehub-core/tests | 0.5天 | ✅ | T8 | test_performance.cpp |
| M3-T12 | 模拟器转换验证 | 测试 | 0.5天 | ⏳ | T9, M2-T11 | 测试报告 |

#### M3 验收标准

- [ ] XmpWriter 正确写入 GCamera 元数据
- [ ] Converter 正确转换华为单/双框架为 Google Motion Photo
- [ ] 输出文件结构正确（模拟器验证）
- [ ] 单张转换时间 ≤ 5秒
- [ ] 单元测试覆盖率 ≥ 85%
- [ ] EXIF 元数据正确保留
- [ ] 模拟器验证通过

---

### 2.4 M4: UI + 预览（Week 3，第 16-19 天）

#### 2.4.1 工具类和数据模型

| 任务ID | 任务描述 | 负责模块 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|---------|------|------|--------|
| M4-T1 | 实现 Constants.ets | livehub-harmonyos/ets/utils | 0.25天 | ✅ | - | Constants.ets |
| M4-T2 | 实现 Logger.ets | livehub-harmonyos/ets/utils | 0.25天 | ✅ | - | Logger.ets |
| M4-T3 | 实现 PhotoItem.ets | livehub-harmonyos/ets/models | 0.25天 | ✅ | - | PhotoItem.ets |
| M4-T4 | 实现 ConversionResult.ets | livehub-harmonyos/ets/models | 0.25天 | ✅ | - | ConversionResult.ets |

#### 2.4.2 服务层

| 任务ID | 任务描述 | 负责模块 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|---------|------|------|--------|
| M4-T5 | 实现 FileService.ets | livehub-harmonyos/ets/services | 0.5天 | ✅ | T1, T2 | FileService.ets |
| M4-T6 | 实现 PathConverter.ets | livehub-harmonyos/ets/services | 0.5天 | ✅ | T5 | PathConverterService.ets |
| M4-T7 | 实现 ErrorHandler.ets | livehub-harmonyos/ets/utils | 0.5天 | ✅ | T1 | ErrorHandler.ets |
| M4-T8 | 实现 ConversionService.ets | livehub-harmonyos/ets/services | 1天 | ✅ | M2-T11, M3-T9, T7 | ConversionService.ets |

#### 2.4.3 UI 页面和组件

| 任务ID | 任务描述 | 负责模块 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|---------|------|------|--------|
| M4-T9 | 实现 Index.ets（主页面） | livehub-harmonyos/ets/pages | 1天 | ✅ | T8 | Index.ets |
| M4-T10 | 实现 PhotoGrid.ets | livehub-harmonyos/ets/components | 0.5天 | ✅ | T3 | PhotoGrid.ets |
| M4-T11 | 实现 FormatSelector.ets | livehub-harmonyos/ets/components | 0.5天 | ✅ | T1 | FormatSelector.ets |
| M4-T12 | 实现 PreviewPage.ets | livehub-harmonyos/ets/pages | 0.5天 | ✅ | T3 | PreviewPage.ets |
| M4-T13 | 实现 ProgressPage.ets | livehub-harmonyos/ets/pages | 0.5天 | ✅ | T4, T8 | ProgressPage.ets |
| M4-T14 | 实现 ResultPage.ets | livehub-harmonyos/ets/pages | 0.5天 | ✅ | T4 | ResultPage.ets |
| M4-T15 | 实现 ProgressIndicator.ets | livehub-harmonyos/ets/components | 0.25天 | ✅ | - | ProgressIndicator.ets |

#### 2.4.4 测试与验证

| 任务ID | 任务描述 | 负责模块 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|---------|------|------|--------|
| M4-T16 | 编写 ArkTS 单元测试 | livehub-harmonyos/ohosTest | 0.5天 | ⏳ | T5-T8 | *.test.ets |
| M4-T17 | 模拟器 UI 验证 | 测试 | 0.5天 | ⏳ | T9-T14 | 测试报告 |

#### M4 验收标准

- [ ] 主页面：选择照片、显示缩略图网格、格式选择
- [ ] 预览页面：静态帧显示（模拟器提示不支持动态）
- [ ] 进度页面：实时进度条、已完成数量
- [ ] 结果页面：成功/失败/跳过统计
- [ ] ConversionService 批量转换可用
- [ ] 单元测试覆盖率 ≥ 80%
- [ ] 模拟器 UI 验证通过

---

### 2.5 M5: 批量 + 分享（Week 4，第 20-22 天）

#### 2.5.1 批量转换优化

| 任务ID | 任务描述 | 负责模块 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|---------|------|------|--------|
| M5-T1 | 实现批量转换并行优化 | livehub-harmonyos/ets/services | 0.5天 | ⏳ | M4-T8 | ConversionService.ets 更新 |
| M5-T2 | 实现取消恢复机制 | livehub-harmonyos/ets/services | 0.5天 | ⏳ | T1 | ConversionService.ets 更新 |

#### 2.5.2 分享功能

| 任务ID | 任务描述 | 负责模块 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|---------|------|------|--------|
| M5-T3 | 实现 ShareService.ets | livehub-harmonyos/ets/services | 0.5天 | ⏳ | - | ShareService.ets |
| M5-T4 | 实现系统分享 Intent | livehub-harmonyos/ets/pages | 0.5天 | ⏳ | T3 | ResultPage.ets 更新 |

#### 2.5.3 错误汇总与重试

| 任务ID | 任务描述 | 负责模块 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|---------|------|------|--------|
| M5-T5 | 实现错误汇总 UI (ErrorSummary.ets) | livehub-harmonyos/ets/components | 0.5天 | ⏳ | M4-T14 | ErrorSummary.ets |
| M5-T6 | 实现失败项重试功能 | livehub-harmonyos/ets/pages | 0.5天 | ⏳ | T5 | ResultPage.ets 更新 |

#### 2.5.4 测试

| 任务ID | 任务描述 | 负责模块 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|---------|------|------|--------|
| M5-T7 | 编写批量转换集成测试 | livehub-harmonyos/ohosTest | 0.5天 | ⏳ | T1, T2 | ConversionService.test.ets 更新 |
| M5-T8 | 编写分享功能测试 | livehub-harmonyos/ohosTest | 0.5天 | ⏳ | T3, T4 | ShareService.test.ets |
| M5-T9 | 模拟器批量验证 | 测试 | 0.5天 | ⏳ | T7, M4-T17 | 测试报告 |

#### M5 验收标准

- [ ] 批量转换并发数=3，10张 ≤ 30秒
- [ ] 取消转换后可恢复进度
- [ ] 系统分享 Intent 构造正确
- [ ] 错误汇总 UI 显示统计
- [ ] 失败项可单独重试
- [ ] 集成测试覆盖率 ≥ 75%

---

### 2.6 M6: 测试验收（Week 4，第 23-25 天）

#### 2.6.1 真机/模拟器测试

| 任务ID | 任务描述 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|------|------|--------|
| M6-T1 | 华为单框架真机检测测试 | 0.5天 | ⏳ | M2 | 测试报告 |
| M6-T2 | 华为双框架真机检测测试 | 0.5天 | ⏳ | M2 | 测试报告 |
| M6-T3 | Google Photos 输出验证 | 0.5天 | ⏳ | M3 | 测试报告 |
| M6-T4 | 小米相册兼容性验证 | 0.5天 | ⏳ | M3 | 测试报告 |
| M6-T5 | 批量性能基准测试 | 0.5天 | ⏳ | M5 | 测试报告 |
| M6-T6 | 分享功能真机测试 | 0.5天 | ⏳ | M5 | 测试报告 |

#### 2.6.2 Bug修复与验收

| 任务ID | 任务描述 | 预估时间 | 状态 | 依赖 | 输出物 |
|-------|---------|---------|------|------|--------|
| M6-T7 | Bug修复（根据测试结果） | 1天 | ⏳ | T1-T6 | 代码修复 |
| M6-T8 | MVP验收清单检查 | 0.5天 | ⏳ | T7 | 验收报告 |
| M6-T9 | 许可证合规检查 | 0.25天 | ⏳ | - | 合规报告 |
| M6-T10 | 编写用户文档 | 0.5天 | ⏳ | T8 | README更新 |
| M6-T11 | 模拟器综合验证 | 0.5天 | ⏳ | T7 | 测试报告 |

#### M6 验收标准

- [ ] 华为单框架检测准确率 ≥ 99%（真机）或 ≥ 90%（模拟器）
- [ ] 华为双框架检测准确率 ≥ 95%（真机）或 ≥ 90%（模拟器）
- [ ] Google Photos 正常播放（真机）或输出结构正确（模拟器）
- [ ] 批量转换 10张 ≤ 30秒
- [ ] 分享到微信/抖音正常接收（真机）或 Intent 正确（模拟器）
- [ ] 所有 P0 Bug 已修复
- [ ] MVP 验收清单全部通过

---

## 三、任务统计

### 3.1 任务数量统计

| 里程碑 | 任务数量 | 预估工作量 |
|--------|---------|-----------|
| M1: 项目骨架 | 10 | 5天 |
| M2: 格式检测 | 12 | 5天 |
| M3: 转换引擎 | 12 | 5天 |
| M4: UI + 预览 | 17 | 4天 |
| M5: 批量 + 分享 | 9 | 3天 |
| M6: 测试验收 | 11 | 3天 |
| **总计** | **61** | **25天** |

### 3.2 里程碑进度

| 里程碑 | 状态 | 进度 |
|--------|------|------|
| M1: 项目骨架 | ✅ 已完成 | 100% |
| M2: 格式检测 | 🔄 进行中 | 67% |
| M3: 转换引擎 | 🔄 进行中 | 67% |
| M4: UI + 预览 | 🔄 进行中 | 88% |
| M5: 批量 + 分享 | ⏳ 待启动 | 44% |
| M6: 测试验收 | ⏳ 待启动 | 0% |

---

## 四、任务依赖关系图

```
关键路径：

M1-T1 ──┬── M1-T3 ── M1-T4 ── M1-T7 ──┐
        │                              │
        ├── M1-T5 ── M1-T6 ────────────┼── M2-T1 ── M2-T3 ── M2-T9 ── M2-T11
        │                              │                │
        └──────────────────────────────┘                │
                                                       │
M2-T3 ── M2-T4 ── M2-T5 ── M2-T6                      │
        │                │                            │
        └────────────────┴── M3-T5 ── M3-T6 ── M3-T7 ── M3-T8 ── M3-T9 ──┐
                                                       │              │
                                       M3-T3 ─────────┘              │
                                       M3-T1 ── M3-T2                │
                                                                      │
                                              M4-T8 ──────────────────┘
                                              │
                                              ├── M4-T9 ── M4-T10/11/12/13/14
                                              │
                                              └── M5-T1 ── M5-T2 ── M5-T3 ── M5-T4
                                                      │
                                                      └── M5-T5 ── M5-T6 ── M5-T7/8
                                                              │
                                                              └── M6-T1~T6 ── M6-T7 ── M6-T8~T11
```

---

## 五、并行任务组

| 周次 | 可并行任务 |
|------|-----------|
| Week 1 | M1-T1 与 M1-T2；M1-T5 与 M1-T6；M1-T8 与 M1-T9 |
| Week 1-2 | M2-T4 与 M2-T5；M2-T7 与其他任务 |
| Week 2-3 | M3-T1 与 M3-T3；M3-T11 与其他任务 |
| Week 3 | M4-T1-T4 可并行；M4-T10-T15 可在 T8 完成后并行 |
| Week 4 | M6-T1-T6 可并行 |

---

## 六、风险预案

| 风险场景 | 影响里程碑 | 预案 |
|---------|-----------|------|
| DevEco Studio 编译失败 | M1 | 使用命令行 hvigor 编译 |
| NAPI 桥接数据传递错误 | M2, M3 | 增加数据类型转换日志 |
| 华为双框架解析失败 | M2 | 支持多版本格式，fallback |
| XMP 不被 Google Photos 识别 | M3 | 真机提前验证 |
| 批量转换内存溢出 | M5 | 减少并发数，监控内存 |
| 检测准确率不达标 | M6 | 收集失败样本，优化逻辑 |

---

*任务清单 v2.0*
*更新日期：2026-06-02*