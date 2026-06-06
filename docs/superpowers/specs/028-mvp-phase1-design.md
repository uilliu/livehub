# LiveHub MVP Phase 1 设计规格

> 版本：2.0
> 设计日期：2026-06-02
> 基于 brainstorming 会议确认
> 状态：已确认

---

## 一、设计概述

### 1.1 MVP 核心目标

**用户定位**：跨平台分享者，以华为手机分享到其他手机为主

**核心场景**：华为用户想把动态照片分享给 iPhone/Android 用户

**功能边界**：
- Phase 1：华为输入 → Google Motion Photo 输出（最小可行）
- Phase 2：增加 Apple Live Photo 输出

### 1.2 Phase 1 功能清单

| 功能 | 优先级 | 说明 |
|------|--------|------|
| 华为单框架检测 | P0 | PhotoAccessHelper API，subtype=3 |
| 华为双框架检测 | P0 | Native 末尾元数据解析（LIVE_xxxx） |
| Google Motion Photo 输出 | P0 | 嵌入文件 + XMP-GCamera |
| 批量选择 | P0 | PhotoViewPicker 多选 |
| 并行转换 | P0 | 后台任务 + 并行处理（并发数=3） |
| 进度显示 | P0 | 实时进度条 + 已完成数量 |
| 预览功能 | P0 | MovingPhotoView 组件，长按播放 |
| 导出分享 | P0 | 系统分享 Intent（微信/抖音等） |
| 错误汇总 UI | P0 | 成功/失败/跳过统计展示 |
| 模拟器验证 | P1 | 无真机时的验证方案 |

### 1.3 Phase 2 功能清单

| 功能 | 优先级 | 说明 |
|------|--------|------|
| Apple Live Photo 输出 | P0 | HEIC/JPG + MOV 分离文件 |
| FFmpeg MOV 转换 | P0 | MP4 → MOV + hvc1 标签 |
| ContentIdentifier 写入 | P0 | Adobe XMP Toolkit |
| 输出格式选择 UI | P0 | Google / Apple 选项 |

---

## 二、项目结构

### 2.1 目录结构

```
livehub/
├── livehub-core/                      # 跨平台核心模块
│   ├── CMakeLists.txt                 # Core 模块构建配置
│   ├── include/
│   │   └── livehub/
│   │       ├── types.h                # 类型定义（枚举、结构体）
│   │       ├── detector.h             # 格式检测接口
│   │       ├── converter.h            # 转换接口
│   │       ├── xmp_writer.h           # XMP 写入接口
│   │       ├── error_codes.h          # 错误码定义
│   │       ├── error.h                # 异常类定义
│   │       ├── huawei_dual_parser.h   # 华为双框架解析器
│   │       └── file_utils.h           # 文件操作工具
│   ├── src/
│   │   ├── detector.cpp               # 格式检测实现
│   │   ├── huawei_single_detector.cpp # 华为单框架检测
│   │   ├── huawei_dual_detector.cpp   # 华为双框架检测
│   │   ├── converter.cpp              # 转换引擎实现
│   │   ├── huawei_to_google.cpp       # 华为→Google转换
│   │   ├── xmp_writer.cpp             # XMP-GCamera 写入实现
│   │   ├── huawei_dual_parser.cpp     # 华为末尾元数据解析
│   │   ├── file_utils.cpp             # 文件操作工具实现
│   │   └── test_data_provider.cpp     # 测试数据提供器
│   ├── libs/                          # 预编译库文件（Phase 2）
│   ├── third_party/                   # Git Submodule（Phase 2）
│   ├── scripts/                       # 跨平台构建脚本
│   │   ├── build_ffmpeg.py            # FFmpeg 编译脚本
│   │   ├── build_ffmpeg.sh            # Shell 脚本
│   │   ├── build_ffmpeg.ps1           # PowerShell 脚本
│   │   ├── build_xmp.py               # XMP Toolkit 编译脚本
│   │   ├── build_libmphoto.py         # libmphoto 编译脚本
│   │   ├── download_prebuilt.py       # 下载预编译库
│   │   └── detect_platform.py        # 平台检测工具
│   ├── tests/
│   │   ├── CMakeLists.txt             # 测试构建配置
│   │   ├── test_main.cpp              # 测试入口
│   │   ├── test_detector.cpp          # 检测器测试
│   │   ├── test_converter.cpp         # 转换器测试
│   │   ├── test_xmp_writer.cpp        # XMP 写入测试
│   │   ├── test_huawei_dual_parser.cpp # 双框架解析测试
│   │   ├── test_napi_bridge.cpp       # NAPI 桥接测试
│   │   ├── test_performance.cpp       # 性能测试
│   │   ├── test_error_codes.cpp       # 错误码测试
│   │   ├── test_file_utils.cpp        # 文件工具测试
│   │   └── test_data/                 # 测试数据目录
│   │       ├── huawei_single/
│   │       ├── huawei_dual/
│   │       ├── google_output/
│   │       ├── static/
│   │       └── edge_cases/
│   └── README.md                      # Core 模块说明
│
├── livehub-harmonyos/                 # HarmonyOS 应用
│   ├── entry/
│   │   ├── src/main/ets/              # ArkTS 源码
│   │   │   ├── entryability/
│   │   │   │   └── EntryAbility.ets   # 应用入口
│   │   │   ├── pages/
│   │   │   │   ├── Index.ets          # 主页面（选择+设置）
│   │   │   │   ├── PreviewPage.ets    # 预览页面
│   │   │   │   ├── ProgressPage.ets   # 转换进度页面
│   │   │   │   └── ResultPage.ets     # 结果页面
│   │   │   ├── components/
│   │   │   │   ├── PhotoGrid.ets      # 照片网格组件
│   │   │   │   ├── ProgressIndicator.ets  # 进度指示器
│   │   │   │   ├── FormatSelector.ets # 格式选择器
│   │   │   │   └── ErrorSummary.ets   # 错误汇总组件
│   │   │   ├── services/
│   │   │   │   ├── ConversionService.ets  # 转换服务（业务逻辑）
│   │   │   │   ├── FileService.ets    # 文件管理服务
│   │   │   │   ├── ShareService.ets   # 分享服务
│   │   │   │   └── PathConverterService.ets # 路径转换服务
│   │   │   ├── models/
│   │   │   │   ├── PhotoItem.ets      # 照片数据模型
│   │   │   │   ├── ConversionTask.ets # 转换任务模型
│   │   │   │   └── ConversionResult.ets  # 转换结果模型
│   │   │   ├── native/
│   │   │   │   └── LiveHubNative.ets  # NAPI 模块封装（TS 接口）
│   │   │   └── utils/
│   │   │   │   ├── Logger.ets         # 日志工具
│   │   │   │   ├── Constants.ets      # 常量定义
│   │   │   │   ├── ErrorHandler.ets   # 错误处理器
│   │   │   │   ├── MockDataProvider.ets # 模拟数据提供器
│   │   │   │   └── TestDataInjector.ets  # 测试数据注入器
│   │   ├── src/main/cpp/              # Native C++（NAPI 桥接）
│   │   │   ├── CMakeLists.txt         # Entry Native 构建配置
│   │   │   ├── napi_init.cpp          # NAPI 模块初始化
│   │   │   ├── napi_bridge.cpp        # NAPI 接口桥接
│   │   │   ├── napi_detect.cpp        # 检测接口 NAPI
│   │   │   ├── napi_convert.cpp       # 转换接口 NAPI
│   │   │   └── napi_test_data.cpp     # 测试数据接口 NAPI
│   │   ├── src/main/resources/        # 资源文件
│   │   │   ├── base/element/          # 字符串、颜色资源
│   │   │   └ rawfile/license/         # 许可证文件
│   │   └── module.json5               # 模块配置
│   ├── AppScope/
│   │   ├── app.json5                  # 应用全局配置
│   │   └── resources/                 # 全局资源
│   ├── build-profile.json5            # 构建配置
│   ├── hvigorfile.ts                  # Hvigor 构建脚本
│   └── oh-package.json5               # 包配置
│
├── docs/                              # 文档（已存在）
├── .claude/                           # Claude 配置（已存在）
├── .github/                           # GitHub CI
│   └── workflows/
│       ├── build.yml                  # Linux/macOS CI
│       ├── build-windows.yml          # Windows CI
│       └── release.yml                # 发布预编译库
├── CLAUDE.md                          # 项目开发指令（已存在）
├── AI_CONTEXT.md                      # 仓库索引（已存在）
└── README.md                          # 项目说明
```

### 2.2 模块职责

| 模块 | 职责 | 技术栈 |
|------|------|--------|
| **livehub-core** | 格式检测、转换引擎、XMP 写入、文件操作 | C++17、无外部依赖（Phase 1） |
| **livehub-harmonyos/cpp** | NAPI 桥接，暴露 Core API 给 ArkTS | C++、NAPI |
| **livehub-harmonyos/ets** | UI 界面、业务逻辑、文件管理、分享 | ArkTS、ArkUI |

### 2.3 第三方库集成策略（混合方案）

**Phase 1**：自实现，无第三方依赖
- XMP-GCamera 写入：Native C++ 拼接 XML
- 文件合并：Native C++ 二进制操作

**Phase 2 预留**：Git Submodule + 预编译库
- FFmpeg：Git Submodule，编译脚本支持 Win/Mac/Linux
- Adobe XMP Toolkit：Git Submodule，预编译库下载
- libmphoto：Git Submodule（可选）

**跨平台构建脚本**：
- Python 统一脚本（推荐）
- Shell (.sh) 用于 Linux/macOS
- PowerShell (.ps1) 用于 Windows

---

## 三、数据流设计

### 3.1 整体数据流

```
用户选择照片 → 文件权限申请 → 路径转换 → 格式检测 → [单框架视频获取] → 转换处理 → 错误处理 → 输出文件 → 分享
```

### 3.2 ArkTS 应用层新增服务

| 服务 | 职责 |
|------|------|
| **FilePermissionService** | 文件权限申请和管理 |
| **PathConverterService** | PhotoAsset URI → 沙箱路径转换 |
| **VideoAssociationService** | 华为单框架关联视频查询 |

### 3.3 NAPI 接口设计

```typescript
// 统一错误码定义（与 Native error_codes.h 对应）
enum ErrorCode {
  SUCCESS = 0,
  ERR_FILE_NOT_FOUND = 1001,
  ERR_FILE_OPEN_FAILED = 1002,
  ERR_FILE_READ_FAILED = 1003,
  ERR_FILE_WRITE_FAILED = 1004,
  ERR_FILE_PERMISSION_DENIED = 1005,
  ERR_FILE_TOO_LARGE = 1006,
  ERR_DISK_SPACE_INSUFFICIENT = 1007,
  ERR_FILE_LOCKED = 1008,
  ERR_INVALID_FORMAT = 2001,
  ERR_METADATA_PARSE_FAILED = 2002,
  ERR_NOT_MOTION_PHOTO = 2003,
  ERR_TAIL_METADATA_INVALID = 2004,
  ERR_VIDEO_EXTRACTION_FAILED = 2005,
  ERR_VIDEO_CODEC_UNSUPPORTED = 2006,
  ERR_VIDEO_DURATION_INVALID = 2007,
  ERR_JPEG_CORRUPTED = 2008,
  ERR_XMP_WRITE_FAILED = 3001,
  ERR_CONVERT_FAILED = 3002,
  ERR_JPEG_PARSE_FAILED = 3003,
  ERR_APP1_INSERT_FAILED = 3004,
  ERR_OUTPUT_PATH_INVALID = 3005,
  ERR_MEMORY_ALLOC_FAILED = 4001,
  ERR_BUFFER_OVERFLOW = 4002,
  ERR_INVALID_PARAMETER = 5001,
  ERR_NULL_POINTER = 5002,
  ERR_PHOTO_PERMISSION_REVOKED = 6001,
  ERR_BACKGROUND_TASK_TIMEOUT = 6002,
  ERR_SHARE_TARGET_REJECTED = 6003,
  ERR_PREVIEW_PLAYBACK_FAILED = 6004,
  ERR_NAPI_CALL_FAILED = 8001,
  ERR_NAPI_ASYNC_CALLBACK_FAILED = 8002,
  TASK_CANCELLED = 7001,
  TASK_PAUSED = 7002,
  ERR_UNKNOWN = 9999,
}

// 统一返回结构
interface NapiResult<T> {
  code: number;
  message: string;
  data?: T;
}

// 格式检测结果
interface FormatDetectionResult {
  format: 'HUAWEI_SINGLE' | 'HUAWEI_DUAL' | 'STATIC_IMAGE';
  fileMode: 'SEPARATE' | 'EMBEDDED';
  imagePath: string;           // 沙箱路径（Native 可访问）
  videoPath?: string;          // 单框架：视频沙箱路径
  videoOffset?: number;        // 双框架：嵌入视频偏移
  videoLength?: number;        // 双框架：视频长度
  metadata?: HuaweiDualMetadata;
}

// 华为双框架末尾元数据（与 livehub-core/include/livehub/types.h HuaweiDualMetadata 对应）
interface HuaweiDualMetadata {
  videoLength: number;
  sightStartMs: number;
  sightEndMs: number;
  version: number;
  coverFrameNum: number;
  hasCinemagraph: boolean;
  cinemaLength?: number;
  versionString: string;
}

// NAPI 接口（异步 Promise）
interface LiveHubNative {
  // 格式检测
  detectFormat(imagePath: string, videoPath?: string): Promise<NapiResult<FormatDetectionResult>>;
  
  // 转换（合并+XMP写入+文件输出）
  convertTo(detection: FormatDetectionResult, outputFormat: string, outputPath: string): Promise<NapiResult<string>>;
  
  // 测试数据提供（模拟器验证用）
  getTestData(name: string): Promise<NapiResult<ArrayBuffer>>;
}
```

### 3.4 核心流程详解

#### 流程 1：格式检测（改进版）

```
输入：PhotoAsset

步骤：
1. ArkTS 层：
   ├─ 申请文件权限（FilePermissionService）
   ├─ 复制文件到沙箱：context.filesDir + "/" + asset.displayName
   ├─ 若 subtype === 3（MOVING_PHOTO）：
   │  └─ 查询关联视频资产（VideoAssociationService）→ 复制视频到沙箱
   └─ 调用 NAPI detectFormat(imagePath, videoPath?)

2. Native 层执行：
   ├─ 若 videoPath 存在 → 返回 HUAWEI_SINGLE（单框架）
   ├─ 否则打开 imagePath，读取末尾 60 字节
   ├─ 检查是否以 "LIVE_" 开头
   ├─ 解析末尾元数据结构：
   │  ├─ [m-40, m)    Video info（LIVE_xxxx）
   │  ├─ [m-40, m-20) Sight tremble（xx:xx）
   │  ├─ [m-60, m-40) Version & Frame（v3_f31_c）
   │  └─ 若含 _c → 读取 CinemagraphInfo 长度
   └─ 返回检测结果

输出：NapiResult<FormatDetectionResult>
```

#### 流程 2：华为单框架 → Google Motion Photo

```
输入：JPG 文件 + MP4 文件（分离文件模式）

步骤（Native 层）：
1. 读取 JPG 文件全部数据
2. 读取 MP4 文件全部数据
3. 合并：[JPEG数据][MP4数据]
4. 计算 videoOffset = MP4文件长度
5. 构造 XMP-GCamera XML：
   ├─ GCamera:MotionPhoto = 1
   ├─ GCamera:MotionPhotoVersion = 1
   └─ GCamera:MotionPhotoOffset = videoOffset
6. 插入 XMP 到 JPEG APP1 区段
7. 写入输出文件

输出：单一 JPG 文件（嵌入 MP4 + XMP-GCamera）
```

#### 流程 3：华为双框架 → Google Motion Photo

```
输入：单一 JPG 文件（嵌入 MP4 + 末尾元数据）

步骤（Native 层）：
1. 解析末尾元数据，获取：
   ├─ videoLength（从 LIVE_xxxx 解析）
   ├─ hasCinemagraph（从版本号检查 _c）
   └─ cinemaLength（若有 CinemagraphInfo）

2. 计算数据偏移（正确公式）：
   ├─ file_size = getFileSize(filePath)
   ├─ video_start = file_size - videoLength - 40
   ├─ video_end = file_size - 60
   ├─ 若 hasCinemagraph：
   │  └─ video_end -= (cinemaLength + 4)
   └─ image_end = video_start

3. 提取数据：
   ├─ 图片数据：[0, image_end)
   └─ 视频数据：[video_start, video_end)

4. 合并文件（去除华为末尾 60 字节）

5. 构造 XMP-GCamera XML 并插入

6. 写入输出文件

输出：单一 JPG 文件（嵌入 MP4 + XMP-GCamera）
```

### 3.5 批量转换并行策略

```typescript
class ConversionService {
  private cancelFlag: boolean = false;
  private concurrency: number = 3;  // 基于 HarmonyOS 后台任务限制
  
  async convertBatch(
    assets: PhotoAssetInfo[],
    outputFormat: string,
    onProgress: (completed: number, total: number, status: string) => void
  ): Promise<ConversionResult[]> {
    
    this.cancelFlag = false;
    const results: ConversionResult[] = [];
    const total = assets.length;
    
    for (let i = 0; i < assets.length && !this.cancelFlag; i += this.concurrency) {
      const chunk = assets.slice(i, i + this.concurrency);
      
      const chunkResults = await Promise.all(
        chunk.map(asset => this.convertSingle(asset, outputFormat))
      );
      
      // 检查取消标志
      if (this.cancelFlag) {
        onProgress(results.length, total, '已取消');
        return results;  // 返回已完成部分
      }
      
      results.push(...chunkResults.filter(r => r !== null));
      onProgress(results.length, total, chunk[chunk.length - 1]?.displayName || '');
    }
    
    return results;
  }
  
  cancel(): void {
    this.cancelFlag = true;
  }
}
```

---

## 四、错误处理设计

### 4.1 错误码体系

```cpp
// livehub-core/include/livehub/error_codes.h

namespace livehub {

enum ErrorCode {
  SUCCESS = 0,
  
  // 文件操作错误 (1000-1099)
  ERR_FILE_NOT_FOUND = 1001,
  ERR_FILE_OPEN_FAILED = 1002,
  ERR_FILE_READ_FAILED = 1003,
  ERR_FILE_WRITE_FAILED = 1004,
  ERR_FILE_PERMISSION_DENIED = 1005,
  ERR_FILE_TOO_LARGE = 1006,
  ERR_DISK_SPACE_INSUFFICIENT = 1007,
  ERR_FILE_LOCKED = 1008,
  
  // 格式解析错误 (2000-2099)
  ERR_INVALID_FORMAT = 2001,
  ERR_METADATA_PARSE_FAILED = 2002,
  ERR_NOT_MOTION_PHOTO = 2003,
  ERR_TAIL_METADATA_INVALID = 2004,
  ERR_VIDEO_EXTRACTION_FAILED = 2005,
  ERR_VIDEO_CODEC_UNSUPPORTED = 2006,
  ERR_VIDEO_DURATION_INVALID = 2007,
  ERR_JPEG_CORRUPTED = 2008,
  
  // 转换错误 (3000-3099)
  ERR_XMP_WRITE_FAILED = 3001,
  ERR_CONVERT_FAILED = 3002,
  ERR_JPEG_PARSE_FAILED = 3003,
  ERR_APP1_INSERT_FAILED = 3004,
  ERR_OUTPUT_PATH_INVALID = 3005,
  
  // 内存错误 (4000-4099)
  ERR_MEMORY_ALLOC_FAILED = 4001,
  ERR_BUFFER_OVERFLOW = 4002,
  
  // 参数错误 (5000-5099)
  ERR_INVALID_PARAMETER = 5001,
  ERR_NULL_POINTER = 5002,
  
  // HarmonyOS 特有错误 (6000-6099)
  ERR_PHOTO_PERMISSION_REVOKED = 6001,
  ERR_BACKGROUND_TASK_TIMEOUT = 6002,
  ERR_SHARE_TARGET_REJECTED = 6003,
  ERR_PREVIEW_PLAYBACK_FAILED = 6004,
  
  // NAPI 错误 (8000-8099)
  ERR_NAPI_CALL_FAILED = 8001,
  ERR_NAPI_ASYNC_CALLBACK_FAILED = 8002,
  
  // 任务状态（非错误）
  TASK_CANCELLED = 7001,
  TASK_PAUSED = 7002,
  
  ERR_UNKNOWN = 9999
};

enum ErrorLevel {
  LEVEL_WARNING,    // 警告：可继续处理
  LEVEL_ERROR,      // 错误：当前项失败，可继续其他
  LEVEL_CRITICAL,   // 严重：需终止整个任务
};

}
```

### 4.2 Native 异常类设计

```cpp
// livehub-core/include/livehub/error.h

namespace livehub {

class Error : public std::runtime_error {
public:
  explicit Error(ErrorCode code, ErrorLevel level = LEVEL_ERROR,
                 const std::string& context = "", bool recoverable = false);
  
  ErrorCode code() const;
  ErrorLevel level() const;
  const std::string& context() const;
  bool isRecoverable() const;
  
  // 工厂方法
  static Error fileNotFound(const std::string& path);
  static Error metadataParseFailed(const std::string& path);
  static Error notMotionPhoto();
  static Error memoryInsufficient();
  
private:
  ErrorCode code_;
  ErrorLevel level_;
  std::string context_;
  bool recoverable_;
};

}
```

### 4.3 NAPI 异常处理

```cpp
#include <hilog/log.h>

extern "C" napi_value DetectFormat(napi_env env, napi_callback_info info) {
  try {
    auto result = detectFormatInternal(env, uri);
    
    napi_value successResult;
    napi_status status = CreateSuccessResult(env, result, &successResult);
    
    if (status != napi_ok) {
      OH_LOG_ERROR(LOG_APP, "LiveHub: NAPI create result failed: %{public}d", status);
      napi_throw_error(env, "8001", "NAPI internal error");
      return CreateErrorResult(env, ERR_NAPI_CALL_FAILED, "NAPI result creation failed");
    }
    
    return successResult;
    
  } catch (const livehub::Error& e) {
    OH_LOG_ERROR(LOG_APP, "LiveHub: Error %{public}d at %{public}s: %{public}s",
                 e.code(), e.context().c_str(), e.what());
    return CreateErrorResult(env, e.code(), e.what());
    
  } catch (const std::exception& e) {
    OH_LOG_ERROR(LOG_APP, "LiveHub: std::exception: %{public}s", e.what());
    return CreateErrorResult(env, ERR_UNKNOWN, e.what());
    
  } catch (...) {
    OH_LOG_ERROR(LOG_APP, "LiveHub: Unknown error in DetectFormat");
    return CreateErrorResult(env, ERR_UNKNOWN, "Unknown error");
  }
}
```

### 4.4 ArkTS 错误处理策略

```typescript
// livehub-harmonyos/ets/utils/ErrorHandler.ets

enum HandlingStrategy {
  SKIP,        // 跳过当前照片，继续处理其他
  RETRY_ONCE,  // 重试一次，仍失败则跳过
  ABORT,       // 终止整个批量任务
}

class ErrorHandler {
  // 用户友好提示映射
  private static USER_MESSAGES: Map<number, string> = new Map([
    [ErrorCode.ERR_FILE_NOT_FOUND, '文件不存在'],
    [ErrorCode.ERR_FILE_PERMISSION_DENIED, '没有文件访问权限'],
    [ErrorCode.ERR_NOT_MOTION_PHOTO, '该照片不是动态照片'],
    [ErrorCode.ERR_METADATA_PARSE_FAILED, '无法识别该动态照片格式'],
    [ErrorCode.ERR_CONVERT_FAILED, '转换失败'],
    [ErrorCode.ERR_MEMORY_ALLOC_FAILED, '内存不足，请减少照片数量'],
    [ErrorCode.ERR_DISK_SPACE_INSUFFICIENT, '存储空间不足'],
    [ErrorCode.ERR_PHOTO_PERMISSION_REVOKED, '相册访问权限已失效'],
    [ErrorCode.ERR_BACKGROUND_TASK_TIMEOUT, '任务暂停，已保存进度'],
    [ErrorCode.ERR_SHARE_TARGET_REJECTED, '目标应用无法接收此文件'],
  ]);
  
  // 处理策略映射
  private static HANDLING_STRATEGY: Map<number, HandlingStrategy> = new Map([
    [ErrorCode.ERR_FILE_NOT_FOUND, HandlingStrategy.SKIP],
    [ErrorCode.ERR_NOT_MOTION_PHOTO, HandlingStrategy.SKIP],
    [ErrorCode.ERR_CONVERT_FAILED, HandlingStrategy.RETRY_ONCE],
    [ErrorCode.ERR_XMP_WRITE_FAILED, HandlingStrategy.RETRY_ONCE],
    [ErrorCode.ERR_MEMORY_ALLOC_FAILED, HandlingStrategy.ABORT],
    [ErrorCode.ERR_DISK_SPACE_INSUFFICIENT, HandlingStrategy.ABORT],
  ]);
}
```

### 4.5 用户界面错误展示

| 错误场景 | 用户提示 | 处理方式 |
|---------|---------|---------|
| 选择静态图片 | "该照片不是动态照片" | 自动过滤，不加入转换列表 |
| 华为双框架元数据损坏 | "无法识别该动态照片格式" | 标记失败，继续处理其他照片 |
| XMP 写入失败 | "转换失败，正在重试..." | 自动重试一次，仍失败则标记 |
| 文件权限问题 | "没有文件访问权限" | 提示检查系统权限设置 |
| 内存不足 | "内存不足，请减少照片数量" | 建议用户减少批量选择数量 |
| 相册权限被撤销 | "相册访问权限已失效" | 提示重新授权，暂停转换 |
| 后台任务超时 | "任务暂停，已保存进度" | 显示恢复按钮 |
| 分享目标拒绝 | "目标应用无法接收此文件" | 提示尝试其他分享方式 |
| 批量任务取消 | "转换已取消，已完成 X 张" | 显示已完成部分，可继续分享 |

### 4.6 批量错误汇总 UI

```
批量完成界面：

┌──────────────────────────────────────┐
│           转换完成                    │
│                                      │
│   ✓ 成功：15 张                      │
│   ✗ 失败：2 张（点击查看详情）       │
│   ⊘ 跳过：3 张（非动态照片）         │
│                                      │
│   ────────────────────────────────   │
│   失败详情：                          │
│   • IMG_005.jpg - 元数据解析失败     │
│   • IMG_012.jpg - XMP写入失败        │
│                                      │
│   [重新尝试失败项] [分享成功项] [完成]│
└──────────────────────────────────────┘
```

---

## 五、测试策略设计

### 5.1 测试分层架构

```
┌─────────────────────────────────────────────────────────────────┐
│  E2E 测试（真机测试）                                            │
│  - 华为单/双框架检测验证                                         │
│  - Google Photos/小米相册识别验证                                │
│  - 性能基准测试                                                  │
│  - 权限授权/拒绝流程测试                                         │
│  - 后台任务超限恢复测试                                          │
│  - 分享功能验证（微信/抖音/QQ）                                  │
│  - 跨版本兼容性测试                                              │
├─────────────────────────────────────────────────────────────────┤
│  集成测试                                                        │
│  - ConversionService 端到端流程测试                              │
│  - 批量转换并行测试                                              │
│  - 错误处理流程测试                                              │
│  - 取消恢复流程测试                                              │
│  - 后台任务流程测试                                              │
├─────────────────────────────────────────────────────────────────┤
│  NAPI 桥接层测试                                                 │
│  - 数据类型转换测试                                              │
│  - 异步回调机制测试                                              │
│  - 错误信息传递测试                                              │
│  - 内存管理测试                                                  │
│  - 大数据传输性能测试                                            │
├─────────────────────────────────────────────────────────────────┤
│  单元测试                                                        │
│  ┌─────────────────────┐  ┌─────────────────────┐              │
│  │ Native C++ 单元测试 │  │ ArkTS 单元测试      │              │
│  │ - FormatDetector    │  │ - ConversionService │              │
│  │ - Converter         │  │ - ErrorHandler      │              │
│  │ - XmpWriter         │  │ - FileService       │              │
│  │ - HuaweiDualParser  │  │ - PathConverter     │              │
│  │ - NapiBridge        │  │ - ShareService      │              │
│  └─────────────────────┘  └─────────────────────┘              │
├─────────────────────────────────────────────────────────────────┤
│  测试数据                                                        │
│  - 华为单框架文件（JPG+MP4）                                     │
│  - 华为双框架文件（v1~v7 各版本）                                │
│  - Google Motion Photo 样本                                     │
│  - 边界情况（空文件、超大文件、0字节视频）                        │
│  - 异常情况（损坏EXIF、损坏视频帧）                              │
│  - 小米格式样本（预留）                                          │
└─────────────────────────────────────────────────────────────────┘
```

### 5.2 测试覆盖率目标

| 模块 | 单元测试覆盖率 | 集成测试覆盖率 |
|------|---------------|---------------|
| **FormatDetector** | ≥ 90% | ≥ 80% |
| **Converter** | ≥ 85% | ≥ 80% |
| **XmpWriter** | ≥ 90% | ≥ 70% |
| **HuaweiDualParser** | ≥ 90% | ≥ 75% |
| **NapiBridge** | ≥ 85% | ≥ 80% |
| **ConversionService** | ≥ 80% | ≥ 90% |
| **ErrorHandler** | ≥ 80% | ≥ 85% |
| **FileService** | ≥ 80% | ≥ 85% |
| **整体** | ≥ 80% | ≥ 75% |

### 5.3 真机测试清单

| 测试项 | 验收标准 | 优先级 |
|-------|---------|--------|
| 华为单框架检测 | 准确率 ≥ 99% | P0 |
| 华为双框架检测 | 准确率 ≥ 95% | P0 |
| 华为版本兼容 | v1~v7 各版本识别 | P0 |
| Google 输出验证 | Google Photos 正常播放 | P0 |
| 小米相册验证 | 小米相册兼容性 | P1 |
| 批量性能（10张） | ≤ 30秒 | P0 |
| 批量性能（50张） | ≤ 3分钟，无崩溃 | P1 |
| 内存占用 | ≤ 200MB | P1 |
| 权限授权流程 | 正确引导授权 | P0 |
| 权限拒绝处理 | 恰当提示引导设置 | P0 |
| 权限中途撤销 | 任务暂停，提示用户 | P1 |
| 后台任务继续 | 切后台再回前台，任务继续 | P0 |
| 后台任务超限 | 10分钟限制，进度保存 | P1 |
| 系统杀后台恢复 | 重开可恢复进度 | P2 |
| 低存储空间 | 提示用户清理 | P1 |
| 微信分享验证 | 正常接收播放 | P0 |
| 抖音分享验证 | 正常上传播放 | P0 |
| QQ分享验证 | 正常接收播放 | P1 |
| 文件管理器保存 | 正常保存到指定目录 | P1 |
| 预览功能 | 长按正常播放 | P1 |
| 预览播放失败 | 显示静态图，提示不可用 | P2 |
| 取消转换恢复 | 可恢复继续转换 | P2 |
| 错误汇总展示 | 正确统计并展示 | P1 |
| 失败项重试 | 单张重试功能可用 | P2 |

### 5.4 性能测试设计

| 测试项 | 目标值 | 测试方法 |
|-------|-------|---------|
| 格式检测时间 | ≤ 1秒 | 单张 10MB 动态照片实测 |
| 单张转换时间 | ≤ 5秒 | 单张转换计时 |
| 批量转换（10张） | ≤ 30秒 | 并发数=3，计时 |
| 内存峰值 | ≤ 200MB | 批量转换监控 |

---

## 六、模拟器验证方案

### 6.1 模拟器验证策略

当无真机时，使用 DevEco Studio 本地模拟器 + 测试数据模拟进行验证。

### 6.2 模拟器验证清单

| 测试项 | 模拟器验证方法 | 真机差异 |
|-------|---------------|---------|
| UI 界面展示 | ✅ 可完整验证 | 无差异 |
| 照片选择 | ⚠️ 使用 MockDataProvider | 模拟器无真实相册 |
| 格式检测 | ✅ 使用 TestDataInjector 提供测试文件 | 检测逻辑一致 |
| 转换处理 | ✅ 可完整验证 | Native 层不受限制 |
| 预览播放 | ❌ 仅验证静态帧显示 | MovingPhotoView 不支持 |
| 进度显示 | ✅ 可完整验证 | 无差异 |
| 分享功能 | ⚠️ 验证 Intent 构造 | 无法验证目标 App |
| 后台任务 | ⚠️ 模拟切换行为 | 真机行为不同 |
| 权限流程 | ⚠️ 模拟权限对话框 | 真机更复杂 |

### 6.3 MockDataProvider 设计

```typescript
// livehub-harmonyos/ets/utils/MockDataProvider.ets

class MockDataProvider {
  // 检测是否为模拟器
  static isEmulator(): boolean {
    return deviceInfoProxy.deviceType === 'emulator';
  }
  
  // 生成模拟 PhotoAsset 数据
  static createMockPhotoAssets(count: number): PhotoAssetInfo[] {
    // 生成混合静态和动态的模拟数据
  }
  
  // 生成模拟华为双框架文件路径
  static createMockHuaweiDualFile(): string {
    // 从测试数据复制到沙箱
  }
}

// ConversionService 自动切换
class ConversionService {
  async selectPhotos(): Promise<PhotoAssetInfo[]> {
    if (MockDataProvider.isEmulator()) {
      return MockDataProvider.createMockPhotoAssets(10);
    } else {
      return await this.realSelectPhotos();
    }
  }
}
```

### 6.4 TestDataInjector 设计

```typescript
// livehub-harmonyos/ets/utils/TestDataInjector.ets

class TestDataInjector {
  // 注入测试数据到沙箱
  static async injectTestData(): Promise<string> {
    const sandboxDir = context.filesDir + '/test_data/';
    
    // 通过 Native 模块获取预制的测试数据
    const testFiles = [
      'huawei_single/image_5mb.jpg',
      'huawei_single/video_3mb.mp4',
      'huawei_dual/normal_v6.jpg',
      'static/normal_jpg.jpg',
    ];
    
    for (const file of testFiles) {
      const data = await LiveHubNative.getTestData(file);
      await FileService.writeFile(sandboxDir + file, data);
    }
    
    return sandboxDir;
  }
}
```

### 6.5 模拟器验收标准补充

| 验收项 | 真机标准 | 模拟器标准 |
|-------|---------|-----------|
| 华为单框架检测准确率 | ≥ 99% | ≥ 90%（使用测试数据） |
| 华为双框架检测准确率 | ≥ 95% | ≥ 90%（使用测试数据） |
| Google 输出验证 | Google Photos 播放 | 输出文件结构正确 |
| 小米相册验证 | 真机播放 | 跳过 |
| 分享功能 | 目标 App 接收 | Intent 构造正确 |

---

## 七、里程碑与任务分解

### 7.1 里程碑总览

| 里程碑 | 时间 | 目标 | 预估工作量 |
|--------|------|------|-----------|
| **M1: 项目骨架** | Week 1（第 1-5 天） | 目录结构、构建配置、NAPI 骨架 | 5 天 |
| **M2: 格式检测** | Week 1-2（第 6-10 天） | 华为单/双框架检测、单元测试 | 5 天 |
| **M3: 转换引擎** | Week 2-3（第 11-15 天） | 转换、XMP 写入、性能测试 | 5 天 |
| **M4: UI + 预览** | Week 3（第 16-19 天） | 页面、组件、服务层 | 4 天 |
| **M5: 批量 + 分享** | Week 4（第 20-22 天） | 并行转换、分享、错误汇总 | 3 天 |
| **M6: 测试验收** | Week 4（第 23-25 天） | 真机/模拟器测试、Bug修复、验收 | 3 天 |

### 7.2 各里程碑验收标准

#### M1 验收标准

- [ ] livehub-core 目录结构完整
- [ ] HarmonyOS 项目可在 DevEco Studio 编译（空项目）
- [ ] CMake 配置正确，Native 模块可链接
- [ ] 错误码和类型定义完整
- [ ] NAPI 模块可调用（返回 mock 数据）
- [ ] 构建脚本三平台可运行
- [ ] GitHub CI 可触发构建

#### M2 验收标准

- [ ] HuaweiDualParser 正确解析 v1-v7 各版本末尾元数据
- [ ] FormatDetector 正确识别华为单/双框架格式
- [ ] 单元测试覆盖率 ≥ 90%
- [ ] NAPI detectFormat 接口可调用
- [ ] 测试数据集覆盖正常、边界、异常场景
- [ ] 模拟器验证通过

#### M3 验收标准

- [ ] XmpWriter 正确写入 GCamera 元数据
- [ ] Converter 正确转换华为单/双框架为 Google Motion Photo
- [ ] 输出文件结构正确（模拟器验证）
- [ ] 单张转换时间 ≤ 5秒
- [ ] 单元测试覆盖率 ≥ 85%
- [ ] EXIF 元数据正确保留
- [ ] 模拟器验证通过

#### M4 验收标准

- [ ] 主页面：选择照片、显示缩略图网格、格式选择
- [ ] 预览页面：静态帧显示（模拟器：提示不支持动态）
- [ ] 进度页面：实时进度条、已完成数量
- [ ] 结果页面：成功/失败/跳过统计
- [ ] ConversionService 批量转换可用
- [ ] 单元测试覆盖率 ≥ 80%
- [ ] 模拟器 UI 验证通过

#### M5 验收标准

- [ ] 批量转换并发数=3，10张 ≤ 30秒
- [ ] 取消转换后可恢复进度
- [ ] 系统分享 Intent 构造正确
- [ ] 错误汇总 UI 显示统计
- [ ] 失败项可单独重试
- [ ] 集成测试覆盖率 ≥ 75%

#### M6 验收标准

- [ ] 华为单框架检测准确率 ≥ 99%（真机）或 ≥ 90%（模拟器）
- [ ] 华为双框架检测准确率 ≥ 95%（真机）或 ≥ 90%（模拟器）
- [ ] Google Photos 正常播放（真机）或输出结构正确（模拟器）
- [ ] 批量转换 10张 ≤ 30秒
- [ ] 分享到微信/抖音正常接收（真机）或 Intent 正确（模拟器）
- [ ] 所有 P0 Bug 已修复
- [ ] MVP 验收清单全部通过

### 7.3 任务依赖关系

```
关键路径：

M1-T1 → M1-T3 → M1-T4 → M1-T7 → M2-T1 → M2-T3 → M2-T9 → M2-T11
                   │
                   └─→ M3-T5 → M3-T6/7 → M3-T8 → M3-T9
                                                   │
                                                   └─→ M4-T8 → M4-T9~14
                                                           │
                                                           └─→ M5-T1~6
                                                                   │
                                                                   └─→ M6-T1~10

并行任务组：
- Week 1: M1-T1 与 M1-T2 可并行；M1-T5 与 M1-T6 可并行
- Week 2: M2-T4 与 M2-T5 可并行
- Week 3: M3-T3 与 M3-T1 可并行；M4-T9~14 可并行
- Week 4: M6-T1~T6 可并行
```

### 7.4 风险预案

| 风险场景 | 影响里程碑 | 预案 |
|---------|-----------|------|
| DevEco Studio 编译失败 | M1 | 使用命令行 hvigor 编译 |
| NAPI 桥接数据传递错误 | M2, M3 | 增加数据类型转换日志 |
| 华为双框架解析失败 | M2 | 支持多版本格式，fallback |
| XMP 不被 Google Photos 识别 | M3 | 真机提前验证 |
| 批量转换内存溢出 | M5 | 减少并发数，监控内存 |
| 检测准确率不达标 | M6 | 收集失败样本，优化逻辑 |

---

## 八、验收标准汇总

### 8.1 MVP Phase 1 验收标准

| 功能模块 | 验收标准 | 验证方法 |
|---------|---------|---------|
| **格式检测** | 华为单框架 ≥ 99%（真机）/ ≥ 90%（模拟器） | 单元测试 + 真机/模拟器 |
| **格式检测** | 华为双框架 ≥ 95%（真机）/ ≥ 90%（模拟器） | 单元测试 + 真机/模拟器 |
| **格式转换** | 输出文件 Google Photos 可播放（真机）或结构正确（模拟器） | 真机/模拟器测试 |
| **批量转换** | 10张 ≤ 30秒 | 性能测试 |
| **批量转换** | 50张 ≤ 3分钟，无崩溃 | 压力测试 |
| **元数据保留** | EXIF 核心字段 ≥ 99% | 单元测试 |
| **性能** | 单张转换 ≤ 5秒 | 性能基准测试 |
| **内存** | 峰值 ≤ 200MB | 监控测试 |
| **分享** | 微信/抖音正常接收（真机）或 Intent 正确（模拟器） | 真机/模拟器测试 |

### 8.2 质量验收标准

| 质量维度 | 标准 |
|---------|-----|
| **代码质量** | 遵循编码规范、单元测试覆盖率 ≥ 80% |
| **文档质量** | 技术文档完整、用户文档清晰 |
| **许可证合规** | Phase 1 无第三方库依赖 |

---

## 九、参考资料

| 文档编号 | 文档名称 | 关键内容 |
|---------|---------|---------|
| 017-mvp-architecture-design.md | MVP 架构设计 v2.0 | 技术架构、转换流程 |
| 022-emui-movingphoto-format.md | EMUI 动态照片格式 | 双框架末尾元数据详细规格 |
| 023-harmonyos-movingphoto-format.md | HarmonyOS 动态照片格式 | 单框架分离文件模式 |
| 024-harmonyos-dual-single-framework-compatibility.md | 单双框架兼容性 | 检测方法、API 差异 |
| 002-android-motion-photo.md | Android 动态照片规范 | GContainer:ItemLength 规范 |
| glossary.md | 统一术语表 | 专业术语与通俗用语映射 |

---

*MVP Phase 1 设计规格 v2.0*
*设计日期：2026-06-02*
*基于 brainstorming 会议确认*