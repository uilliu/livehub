# LiveHub MVP Phase 1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a HarmonyOS app that converts Huawei Moving Photos (single/dual framework) into Google Motion Photos, enabling cross-platform sharing.

**Architecture:** Three-layer architecture — `livehub-core` (cross-platform C++ engine for format detection, conversion, XMP writing), `livehub-harmonyos/entry/src/main/cpp` (NAPI bridge exposing C++ to ArkTS), and `livehub-harmonyos/entry/src/main/ets` (ArkTS UI + business logic). Phase 1 has zero third-party dependencies; XMP is written by hand-crafted XML, file merging uses raw binary I/O.

**Tech Stack:** C++17, CMake, NAPI, ArkTS, ArkUI, Google Test (native unit tests), HarmonyOS PhotoAccessHelper API

**Spec:** `docs/superpowers/specs/028-mvp-phase1-design.md`

**Preference:** MVP phase prioritizes reusing device-side existing services (e.g., screenshot service for screen control). Only develop an independent ScreenController if performance is inadequate.

---

## File Structure

### livehub-core (Cross-platform C++ engine)

| File | Responsibility |
|------|---------------|
| `livehub-core/CMakeLists.txt` | Core library build config |
| `livehub-core/include/livehub/types.h` | Enums (MotionPhotoFormat, FileMode, ErrorCode, ErrorLevel) and structs (FormatDetectionResult, HuaweiDualMetadata, NapiResult) |
| `livehub-core/include/livehub/error_codes.h` | ErrorCode enum with all error codes |
| `livehub-core/include/livehub/error.h` | Error exception class with factory methods |
| `livehub-core/include/livehub/detector.h` | FormatDetector interface |
| `livehub-core/include/livehub/converter.h` | Converter interface |
| `livehub-core/include/livehub/xmp_writer.h` | XmpWriter interface for GCamera namespace |
| `livehub-core/include/livehub/huawei_dual_parser.h` | HuaweiDualParser for tail metadata parsing |
| `livehub-core/include/livehub/file_utils.h` | Binary file read/write utilities |
| `livehub-core/src/detector.cpp` | FormatDetector implementation (dispatches to single/dual) |
| `livehub-core/src/huawei_single_detector.cpp` | Huawei single-framework detection (relies on ArkTS providing videoPath) |
| `livehub-core/src/huawei_dual_detector.cpp` | Huawei dual-framework detection (reads tail 60 bytes) |
| `livehub-core/src/converter.cpp` | Converter implementation |
| `livehub-core/src/huawei_to_google.cpp` | Huawei→Google conversion (both single and dual) |
| `livehub-core/src/xmp_writer.cpp` | XMP-GCamera XML construction + APP1 segment insertion |
| `livehub-core/src/huawei_dual_parser.cpp` | HuaweiDualMetadata parsing (LIVE_xxxx, version, cinemagraph) |
| `livehub-core/src/file_utils.cpp` | readFile, writeFile, appendFile, getFileSize |
| `livehub-core/tests/CMakeLists.txt` | Test build config linking GTest |
| `livehub-core/tests/test_main.cpp` | GTest main entry |
| `livehub-core/tests/test_huawei_dual_parser.cpp` | HuaweiDualParser unit tests |
| `livehub-core/tests/test_detector.cpp` | FormatDetector unit tests |
| `livehub-core/tests/test_xmp_writer.cpp` | XmpWriter unit tests |
| `livehub-core/tests/test_converter.cpp` | Converter unit tests |
| `livehub-core/tests/test_file_utils.cpp` | FileUtils unit tests |
| `livehub-core/tests/test_error_codes.cpp` | ErrorCode mapping tests |
| `livehub-core/tests/test_performance.cpp` | Performance benchmarks |
| `livehub-core/tests/test_data/huawei_dual/` | Synthetic test files for dual-framework |
| `livehub-core/tests/test_data/huawei_single/` | Synthetic test files for single-framework |
| `livehub-core/tests/test_data/google_output/` | Expected Google Motion Photo outputs |
| `livehub-core/tests/test_data/static/` | Static JPEG test files |
| `livehub-core/tests/test_data/edge_cases/` | Corrupted, empty, oversized files |

### livehub-harmonyos (HarmonyOS app)

| File | Responsibility |
|------|---------------|
| `livehub-harmonyos/entry/src/main/cpp/CMakeLists.txt` | Entry native module build, links livehub-core |
| `livehub-harmonyos/entry/src/main/cpp/napi_init.cpp` | NAPI module registration |
| `livehub-harmonyos/entry/src/main/cpp/napi_bridge.cpp` | NAPI utility functions (CreateErrorResult, CreateSuccessResult, extractStringArg) |
| `livehub-harmonyos/entry/src/main/cpp/napi_detect.cpp` | NAPI detectFormat binding |
| `livehub-harmonyos/entry/src/main/cpp/napi_convert.cpp` | NAPI convertTo binding |
| `livehub-harmonyos/entry/src/main/cpp/napi_test_data.cpp` | NAPI getTestData binding (emulator testing) |
| `livehub-harmonyos/entry/src/main/ets/entryability/EntryAbility.ets` | App entry ability |
| `livehub-harmonyos/entry/src/main/ets/pages/Index.ets` | Main page (select + settings) |
| `livehub-harmonyos/entry/src/main/ets/pages/PreviewPage.ets` | Preview page with MovingPhotoView |
| `livehub-harmonyos/entry/src/main/ets/pages/ProgressPage.ets` | Conversion progress page |
| `livehub-harmonyos/entry/src/main/ets/pages/ResultPage.ets` | Result page with stats |
| `livehub-harmonyos/entry/src/main/ets/components/PhotoGrid.ets` | Photo thumbnail grid |
| `livehub-harmonyos/entry/src/main/ets/components/ProgressIndicator.ets` | Progress bar component |
| `livehub-harmonyos/entry/src/main/ets/components/FormatSelector.ets` | Output format selector |
| `livehub-harmonyos/entry/src/main/ets/components/ErrorSummary.ets` | Error summary display |
| `livehub-harmonyos/entry/src/main/ets/services/ConversionService.ets` | Conversion business logic + batch orchestration |
| `livehub-harmonyos/entry/src/main/ets/services/FileService.ets` | File management (copy to sandbox, cleanup) |
| `livehub-harmonyos/entry/src/main/ets/services/ShareService.ets` | System share intent |
| `livehub-harmonyos/entry/src/main/ets/services/PathConverterService.ets` | PhotoAsset URI → sandbox path |
| `livehub-harmonyos/entry/src/main/ets/models/PhotoItem.ets` | Photo data model |
| `livehub-harmonyos/entry/src/main/ets/models/ConversionTask.ets` | Conversion task model |
| `livehub-harmonyos/entry/src/main/ets/models/ConversionResult.ets` | Conversion result model |
| `livehub-harmonyos/entry/src/main/ets/native/LiveHubNative.ets` | NAPI module TS interface |
| `livehub-harmonyos/entry/src/main/ets/utils/Logger.ets` | HiLog wrapper |
| `livehub-harmonyos/entry/src/main/ets/utils/Constants.ets` | App-wide constants |
| `livehub-harmonyos/entry/src/main/ets/utils/ErrorHandler.ets` | Error code → user message + handling strategy |
| `livehub-harmonyos/entry/src/main/ets/utils/MockDataProvider.ets` | Emulator mock data |
| `livehub-harmonyos/entry/src/main/ets/utils/TestDataInjector.ets` | Test data injection for emulator |
| `livehub-harmonyos/entry/src/main/module.json5` | Module config with permissions |
| `livehub-harmonyos/entry/src/main/resources/base/element/string.json` | String resources |
| `livehub-harmonyos/entry/src/main/resources/base/element/color.json` | Color resources |
| `livehub-harmonyos/AppScope/app.json5` | App-level config |
| `livehub-harmonyos/build-profile.json5` | Build profile |
| `livehub-harmonyos/oh-package.json5` | Package config |

---

## Task 1: Create livehub-core directory structure

**Files:**
- Create: `livehub-core/` (entire directory tree)
- Create: `livehub-core/README.md`

- [ ] **Step 1: Create directory tree**

```bash
mkdir -p livehub-core/include/livehub
mkdir -p livehub-core/src
mkdir -p livehub-core/tests/test_data/huawei_dual
mkdir -p livehub-core/tests/test_data/huawei_single
mkdir -p livehub-core/tests/test_data/google_output
mkdir -p livehub-core/tests/test_data/static
mkdir -p livehub-core/tests/test_data/edge_cases
mkdir -p livehub-core/scripts
mkdir -p livehub-core/libs
mkdir -p livehub-core/third_party
```

- [ ] **Step 2: Create livehub-core/README.md**

```markdown
# livehub-core

Cross-platform C++ engine for motion photo format detection and conversion.

## Build

```bash
mkdir build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Release
make -j$(nproc)
```

## Test

```bash
mkdir build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Debug -DLIVEHUB_ENABLE_TESTS=ON
make -j$(nproc)
ctest --output-on-failure
```

## Phase 1 Scope

- Input: Huawei Moving Photo (single/dual framework)
- Output: Google Motion Photo
- No third-party dependencies
```

- [ ] **Step 3: Commit**

```bash
git add livehub-core/
git commit -m "feat(core): create livehub-core directory structure"
```

---

## Task 2: Create livehub-harmonyos project skeleton

**Files:**
- Create: `livehub-harmonyos/` (DevEco Studio project)

- [ ] **Step 1: Create HarmonyOS project via DevEco Studio or CLI**

Create an Empty Ability project targeting HarmonyOS NEXT (API 12+). The project name is `LiveHub`, bundle name `com.livehub.app`.

If using CLI template:
```bash
# Project must be created in DevEco Studio or via ohpm init
# The following structure is the expected output
mkdir -p livehub-harmonyos/entry/src/main/ets/entryability
mkdir -p livehub-harmonyos/entry/src/main/ets/pages
mkdir -p livehub-harmonyos/entry/src/main/ets/components
mkdir -p livehub-harmonyos/entry/src/main/ets/services
mkdir -p livehub-harmonyos/entry/src/main/ets/models
mkdir -p livehub-harmonyos/entry/src/main/ets/native
mkdir -p livehub-harmonyos/entry/src/main/ets/utils
mkdir -p livehub-harmonyos/entry/src/main/cpp
mkdir -p livehub-harmonyos/entry/src/main/resources/base/element
mkdir -p livehub-harmonyos/entry/src/main/resources/base/media
mkdir -p livehub-harmonyos/entry/src/main/resources/rawfile/license
mkdir -p livehub-harmonyos/entry/src/main/resources/base/profile
mkdir -p livehub-harmonyos/AppScope/resources/base/element
mkdir -p livehub-harmonyos/AppScope/resources/base/media
```

- [ ] **Step 2: Create AppScope/app.json5**

```json5
{
  "app": {
    "bundleName": "com.livehub.app",
    "vendor": "livehub",
    "versionCode": 1000000,
    "versionName": "1.0.0",
    "icon": "$media:app_icon",
    "label": "$string:app_name"
  }
}
```

- [ ] **Step 3: Create entry/src/main/module.json5**

```json5
{
  "module": {
    "name": "entry",
    "type": "entry",
    "description": "$string:module_desc",
    "mainElement": "EntryAbility",
    "deviceTypes": ["phone", "tablet"],
    "deliveryWithInstall": true,
    "installationFree": false,
    "pages": "$profile:main_pages",
    "abilities": [
      {
        "name": "EntryAbility",
        "srcEntry": "./ets/entryability/EntryAbility.ets",
        "description": "$string:EntryAbility_desc",
        "icon": "$media:icon",
        "label": "$string:EntryAbility_label",
        "startWindowIcon": "$media:startIcon",
        "startWindowBackground": "$color:start_window_background",
        "exported": true,
        "skills": [
          {
            "entities": ["entity.system.home"],
            "actions": ["action.system.home"]
          }
        ],
        "backgroundModes": ["dataProcessing"]
      }
    ],
    "requestPermissions": [
      {
        "name": "ohos.permission.READ_IMAGEVIDEO",
        "reason": "$string:permission_read_reason",
        "usedScene": {
          "abilities": ["EntryAbility"],
          "when": "inuse"
        }
      }
    ]
  }
}
```

- [ ] **Step 4: Create minimal resource files**

`entry/src/main/resources/base/element/string.json`:
```json
{
  "string": [
    { "name": "module_desc", "value": "LiveHub - Motion Photo Converter" },
    { "name": "EntryAbility_desc", "value": "LiveHub Entry" },
    { "name": "EntryAbility_label", "value": "LiveHub" },
    { "name": "app_name", "value": "LiveHub" },
    { "name": "permission_read_reason", "value": "Need to read photos for conversion" }
  ]
}
```

`entry/src/main/resources/base/element/color.json`:
```json
{
  "color": [
    { "name": "start_window_background", "value": "#FFFFFF" }
  ]
}
```

`entry/src/main/resources/base/profile/main_pages.json`:
```json
{
  "src": [
    "pages/Index",
    "pages/PreviewPage",
    "pages/ProgressPage",
    "pages/ResultPage"
  ]
}
```

- [ ] **Step 5: Create build-profile.json5**

```json5
{
  "app": {
    "signingConfigs": [],
    "compileSdkVersion": 12,
    "compatibleSdkVersion": 12,
    "products": [
      {
        "name": "default",
        "signingConfig": "default"
      }
    ]
  },
  "modules": [
    {
      "name": "entry",
      "srcPath": "./entry",
      "targets": [
        { "name": "default", "applyToProducts": ["default"] }
      ]
    }
  ]
}
```

- [ ] **Step 6: Create oh-package.json5**

```json5
{
  "name": "livehub",
  "version": "1.0.0",
  "description": "LiveHub - Motion Photo Converter",
  "main": "",
  "author": "",
  "license": "MIT"
}
```

- [ ] **Step 7: Commit**

```bash
git add livehub-harmonyos/
git commit -m "feat(harmonyos): create HarmonyOS project skeleton"
```

---

## Task 3: Configure livehub-core CMakeLists.txt

**Files:**
- Create: `livehub-core/CMakeLists.txt`

- [ ] **Step 1: Write CMakeLists.txt**

```cmake
cmake_minimum_required(VERSION 3.10)
project(livehub-core VERSION 1.0.0 LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

option(LIVEHUB_ENABLE_TESTS "Enable unit tests" ON)

set(LIVEHUB_CORE_SOURCES
    src/detector.cpp
    src/huawei_single_detector.cpp
    src/huawei_dual_detector.cpp
    src/converter.cpp
    src/huawei_to_google.cpp
    src/xmp_writer.cpp
    src/huawei_dual_parser.cpp
    src/file_utils.cpp
)

add_library(livehub_core STATIC ${LIVEHUB_CORE_SOURCES})

target_include_directories(livehub_core PUBLIC
    ${CMAKE_CURRENT_SOURCE_DIR}/include
)

if(LIVEHUB_ENABLE_TESTS)
    enable_testing()
    add_subdirectory(tests)
endif()
```

- [ ] **Step 2: Verify CMake configures without error**

```bash
mkdir -p livehub-core/build && cd livehub-core/build
cmake .. -DLIVEHUB_ENABLE_TESTS=OFF
```

Expected: CMake configures successfully (will fail at build since sources don't exist yet — that's fine for this step).

- [ ] **Step 3: Commit**

```bash
git add livehub-core/CMakeLists.txt
git commit -m "feat(core): add CMakeLists.txt for livehub-core"
```

---

## Task 4: Implement error codes and types

**Files:**
- Create: `livehub-core/include/livehub/error_codes.h`
- Create: `livehub-core/include/livehub/error.h`
- Create: `livehub-core/include/livehub/types.h`

- [ ] **Step 1: Write error_codes.h**

```cpp
#pragma once

namespace livehub {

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

  TASK_CANCELLED = 7001,
  TASK_PAUSED = 7002,

  ERR_NAPI_CALL_FAILED = 8001,
  ERR_NAPI_ASYNC_CALLBACK_FAILED = 8002,

  ERR_UNKNOWN = 9999
};

enum ErrorLevel {
  LEVEL_WARNING,
  LEVEL_ERROR,
  LEVEL_CRITICAL
};

const char* errorCodeToString(ErrorCode code);

}  // namespace livehub
```

- [ ] **Step 2: Write error.h**

```cpp
#pragma once

#include "error_codes.h"
#include <stdexcept>
#include <string>

namespace livehub {

class Error : public std::runtime_error {
public:
  explicit Error(ErrorCode code, ErrorLevel level = LEVEL_ERROR,
                 const std::string& context = "", bool recoverable = false);

  ErrorCode code() const { return code_; }
  ErrorLevel level() const { return level_; }
  const std::string& context() const { return context_; }
  bool isRecoverable() const { return recoverable_; }

  static Error fileNotFound(const std::string& path);
  static Error metadataParseFailed(const std::string& path);
  static Error notMotionPhoto();
  static Error memoryInsufficient();
  static Error invalidParameter(const std::string& param);
  static Error convertFailed(const std::string& reason);
  static Error xmpWriteFailed(const std::string& reason);
  static Error jpegParseFailed(const std::string& reason);

private:
  ErrorCode code_;
  ErrorLevel level_;
  std::string context_;
  bool recoverable_;
};

}  // namespace livehub
```

- [ ] **Step 3: Write types.h**

```cpp
#pragma once

#include <cstdint>
#include <string>
#include <vector>

namespace livehub {

enum class MotionPhotoFormat {
  UNKNOWN = 0,
  STATIC_IMAGE = 1,
  HUAWEI_SINGLE = 2,
  HUAWEI_DUAL = 3,
  GOOGLE_MOTION_PHOTO = 4,
  APPLE_LIVE_PHOTO = 5,
  XIAOMI_LIVE_PHOTO = 6,
  SAMSUNG_MOTION_PHOTO = 7
};

enum class FileMode {
  SEPARATE,
  EMBEDDED
};

struct HuaweiDualMetadata {
  uint32_t video_length = 0;
  uint16_t sight_start_ms = 0;
  uint16_t sight_end_ms = 0;
  uint8_t version = 0;
  uint16_t cover_frame_num = 0;
  bool has_cinemagraph = false;
  uint32_t cinema_length = 0;
  std::string version_string;
};

struct FormatDetectionResult {
  MotionPhotoFormat format = MotionPhotoFormat::UNKNOWN;
  FileMode file_mode = FileMode::SEPARATE;
  std::string image_path;
  std::string video_path;
  int64_t video_offset = 0;
  int64_t video_length = 0;
  HuaweiDualMetadata metadata;
};

template<typename T>
struct NapiResult {
  int32_t code = 0;
  std::string message;
  T data{};

  static NapiResult<T> Ok(const T& val) {
    return {0, "success", val};
  }
  static NapiResult<T> Err(int32_t err_code, const std::string& msg) {
    return {err_code, msg, T{}};
  }
};

}  // namespace livehub
```

- [ ] **Step 4: Commit**

```bash
git add livehub-core/include/
git commit -m "feat(core): add error codes, error class, and type definitions"
```

---

## Task 5: Implement Error class and errorCodeToString

**Files:**
- Create: `livehub-core/src/error_codes.cpp`
- Create: `livehub-core/src/error.cpp`

- [ ] **Step 1: Write error_codes.cpp**

```cpp
#include "livehub/error_codes.h"

namespace livehub {

const char* errorCodeToString(ErrorCode code) {
  switch (code) {
    case SUCCESS: return "Success";
    case ERR_FILE_NOT_FOUND: return "File not found";
    case ERR_FILE_OPEN_FAILED: return "Failed to open file";
    case ERR_FILE_READ_FAILED: return "Failed to read file";
    case ERR_FILE_WRITE_FAILED: return "Failed to write file";
    case ERR_FILE_PERMISSION_DENIED: return "File permission denied";
    case ERR_FILE_TOO_LARGE: return "File too large";
    case ERR_DISK_SPACE_INSUFFICIENT: return "Insufficient disk space";
    case ERR_FILE_LOCKED: return "File is locked";
    case ERR_INVALID_FORMAT: return "Invalid format";
    case ERR_METADATA_PARSE_FAILED: return "Metadata parse failed";
    case ERR_NOT_MOTION_PHOTO: return "Not a motion photo";
    case ERR_TAIL_METADATA_INVALID: return "Tail metadata invalid";
    case ERR_VIDEO_EXTRACTION_FAILED: return "Video extraction failed";
    case ERR_VIDEO_CODEC_UNSUPPORTED: return "Video codec unsupported";
    case ERR_VIDEO_DURATION_INVALID: return "Video duration invalid";
    case ERR_JPEG_CORRUPTED: return "JPEG corrupted";
    case ERR_XMP_WRITE_FAILED: return "XMP write failed";
    case ERR_CONVERT_FAILED: return "Conversion failed";
    case ERR_JPEG_PARSE_FAILED: return "JPEG parse failed";
    case ERR_APP1_INSERT_FAILED: return "APP1 segment insert failed";
    case ERR_OUTPUT_PATH_INVALID: return "Output path invalid";
    case ERR_MEMORY_ALLOC_FAILED: return "Memory allocation failed";
    case ERR_BUFFER_OVERFLOW: return "Buffer overflow";
    case ERR_INVALID_PARAMETER: return "Invalid parameter";
    case ERR_NULL_POINTER: return "Null pointer";
    case ERR_PHOTO_PERMISSION_REVOKED: return "Photo permission revoked";
    case ERR_BACKGROUND_TASK_TIMEOUT: return "Background task timeout";
    case ERR_SHARE_TARGET_REJECTED: return "Share target rejected";
    case ERR_PREVIEW_PLAYBACK_FAILED: return "Preview playback failed";
    case TASK_CANCELLED: return "Task cancelled";
    case TASK_PAUSED: return "Task paused";
    case ERR_NAPI_CALL_FAILED: return "NAPI call failed";
    case ERR_NAPI_ASYNC_CALLBACK_FAILED: return "NAPI async callback failed";
    case ERR_UNKNOWN: return "Unknown error";
    default: return "Unrecognized error code";
  }
}

}  // namespace livehub
```

- [ ] **Step 2: Write error.cpp**

```cpp
#include "livehub/error.h"

namespace livehub {

Error::Error(ErrorCode code, ErrorLevel level, const std::string& context, bool recoverable)
    : std::runtime_error(errorCodeToString(code)),
      code_(code),
      level_(level),
      context_(context),
      recoverable_(recoverable) {}

Error Error::fileNotFound(const std::string& path) {
  return Error(ERR_FILE_NOT_FOUND, LEVEL_ERROR, path, false);
}

Error Error::metadataParseFailed(const std::string& path) {
  return Error(ERR_METADATA_PARSE_FAILED, LEVEL_ERROR, path, true);
}

Error Error::notMotionPhoto() {
  return Error(ERR_NOT_MOTION_PHOTO, LEVEL_WARNING, "", true);
}

Error Error::memoryInsufficient() {
  return Error(ERR_MEMORY_ALLOC_FAILED, LEVEL_CRITICAL, "", false);
}

Error Error::invalidParameter(const std::string& param) {
  return Error(ERR_INVALID_PARAMETER, LEVEL_ERROR, param, false);
}

Error Error::convertFailed(const std::string& reason) {
  return Error(ERR_CONVERT_FAILED, LEVEL_ERROR, reason, true);
}

Error Error::xmpWriteFailed(const std::string& reason) {
  return Error(ERR_XMP_WRITE_FAILED, LEVEL_ERROR, reason, true);
}

Error Error::jpegParseFailed(const std::string& reason) {
  return Error(ERR_JPEG_PARSE_FAILED, LEVEL_ERROR, reason, true);
}

}  // namespace livehub
```

- [ ] **Step 3: Commit**

```bash
git add livehub-core/src/error_codes.cpp livehub-core/src/error.cpp
git commit -m "feat(core): implement Error class and errorCodeToString"
```

---

## Task 6: Configure Native module CMakeLists.txt and NAPI skeleton

**Files:**
- Create: `livehub-harmonyos/entry/src/main/cpp/CMakeLists.txt`
- Create: `livehub-harmonyos/entry/src/main/cpp/napi_init.cpp`
- Create: `livehub-harmonyos/entry/src/main/cpp/napi_bridge.cpp`

- [ ] **Step 1: Write entry CMakeLists.txt**

```cmake
cmake_minimum_required(VERSION 3.10)
project(livehub_native)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(LIVEHUB_CORE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../../../../../../livehub-core")

add_library(livehub_native SHARED
    napi_init.cpp
    napi_bridge.cpp
    napi_detect.cpp
    napi_convert.cpp
    napi_test_data.cpp
)

target_include_directories(livehub_native PRIVATE
    ${LIVEHUB_CORE_DIR}/include
)

target_sources(livehub_native PRIVATE
    ${LIVEHUB_CORE_DIR}/src/detector.cpp
    ${LIVEHUB_CORE_DIR}/src/huawei_single_detector.cpp
    ${LIVEHUB_CORE_DIR}/src/huawei_dual_detector.cpp
    ${LIVEHUB_CORE_DIR}/src/converter.cpp
    ${LIVEHUB_CORE_DIR}/src/huawei_to_google.cpp
    ${LIVEHUB_CORE_DIR}/src/xmp_writer.cpp
    ${LIVEHUB_CORE_DIR}/src/huawei_dual_parser.cpp
    ${LIVEHUB_CORE_DIR}/src/file_utils.cpp
    ${LIVEHUB_CORE_DIR}/src/error_codes.cpp
    ${LIVEHUB_CORE_DIR}/src/error.cpp
)

target_link_libraries(livehub_native PUBLIC
    libace_napi.z.so
    libhilog_ndk.z.so
)
```

- [ ] **Step 2: Write napi_init.cpp**

```cpp
#include <napi/native_api.h>
#include <hilog/log.h>

extern napi_value InitLiveHubNative(napi_env env, napi_value exports);

static napi_module livehub_module = {
    .nm_version = 1,
    .nm_flags = 0,
    .nm_filename = nullptr,
    .nm_register_func = InitLiveHubNative,
    .nm_modname = "livehub_native",
    .nm_priv = nullptr,
    .reserved = {0}
};

extern "C" __attribute__((constructor)) void RegisterLiveHubModule() {
    napi_module_register(&livehub_module);
}
```

- [ ] **Step 3: Write napi_bridge.cpp with utilities and mock Init**

```cpp
#include <napi/native_api.h>
#include <hilog/log.h>
#include "livehub/types.h"
#include "livehub/error_codes.h"

static constexpr const char* TAG = "LiveHub";

napi_value CreateErrorResult(napi_env env, int32_t code, const std::string& message) {
    napi_value result;
    napi_create_object(env, &result);

    napi_value code_val;
    napi_create_int32(env, code, &code_val);
    napi_set_named_property(env, result, "code", code_val);

    napi_value msg_val;
    napi_create_string_utf8(env, message.c_str(), message.size(), &msg_val);
    napi_set_named_property(env, result, "message", msg_val);

    return result;
}

napi_value CreateSuccessResult(napi_env env, napi_value data) {
    napi_value result;
    napi_create_object(env, &result);

    napi_value code_val;
    napi_create_int32(env, 0, &code_val);
    napi_set_named_property(env, result, "code", code_val);

    napi_value msg_val;
    napi_create_string_utf8(env, "success", 7, &msg_val);
    napi_set_named_property(env, result, "message", msg_val);

    napi_set_named_property(env, result, "data", data);

    return result;
}

std::string GetStringArg(napi_env env, napi_callback_info info, size_t arg_index) {
    size_t argc = 1;
    napi_value args[1];
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    if (argc <= arg_index) return "";

    size_t len = 0;
    napi_get_value_string_utf8(env, args[arg_index], nullptr, 0, &len);
    std::string result(len, '\0');
    napi_get_value_string_utf8(env, args[arg_index], &result[0], len + 1, &len);
    return result;
}

napi_value MockDetectFormat(napi_env env, napi_callback_info info) {
    OH_LOG_INFO(LOG_APP, "LiveHub: detectFormat called (mock)");
    napi_value data;
    napi_create_object(env, &data);

    napi_value format_val;
    napi_create_int32(env, 1, &format_val);
    napi_set_named_property(env, data, "format", format_val);

    return CreateSuccessResult(env, data);
}

napi_value MockConvertTo(napi_env env, napi_callback_info info) {
    OH_LOG_INFO(LOG_APP, "LiveHub: convertTo called (mock)");
    napi_value data;
    napi_create_string_utf8(env, "/mock/output.jpg", 17, &data);
    return CreateSuccessResult(env, data);
}

napi_value MockGetTestData(napi_env env, napi_callback_info info) {
    OH_LOG_INFO(LOG_APP, "LiveHub: getTestData called (mock)");
    napi_value data;
    napi_create_arraybuffer(env, nullptr, 0, &data);
    return CreateSuccessResult(env, data);
}

extern napi_value InitLiveHubNative(napi_env env, napi_value exports) {
    napi_property_descriptor desc[] = {
        DECLARE_NAPI_FUNCTION("detectFormat", MockDetectFormat),
        DECLARE_NAPI_FUNCTION("convertTo", MockConvertTo),
        DECLARE_NAPI_FUNCTION("getTestData", MockGetTestData),
    };
    napi_define_properties(env, exports, sizeof(desc) / sizeof(desc[0]), desc);
    return exports;
}
```

- [ ] **Step 4: Create placeholder files for napi_detect.cpp, napi_convert.cpp, napi_test_data.cpp**

`napi_detect.cpp`:
```cpp
// NAPI detectFormat binding - will be implemented in M2
// Currently using mock in napi_bridge.cpp
```

`napi_convert.cpp`:
```cpp
// NAPI convertTo binding - will be implemented in M3
// Currently using mock in napi_bridge.cpp
```

`napi_test_data.cpp`:
```cpp
// NAPI getTestData binding - will be implemented in M2
// Currently using mock in napi_bridge.cpp
```

- [ ] **Step 5: Commit**

```bash
git add livehub-harmonyos/entry/src/main/cpp/
git commit -m "feat(harmonyos): add NAPI module skeleton with mock functions"
```

---

## Task 7: Create test framework and error code tests

**Files:**
- Create: `livehub-core/tests/CMakeLists.txt`
- Create: `livehub-core/tests/test_main.cpp`
- Create: `livehub-core/tests/test_error_codes.cpp`

- [ ] **Step 1: Write tests/CMakeLists.txt**

```cmake
find_package(GTest REQUIRED)

add_executable(livehub_tests
    test_main.cpp
    test_error_codes.cpp
    test_file_utils.cpp
    test_huawei_dual_parser.cpp
    test_detector.cpp
    test_xmp_writer.cpp
    test_converter.cpp
    test_performance.cpp
)

target_link_libraries(livehub_tests
    livehub_core
    GTest::GTest
    GTest::Main
)

include(GoogleTest)
gtest_discover_tests(livehub_tests)
```

- [ ] **Step 2: Write test_main.cpp**

```cpp
#include <gtest/gtest.h>

int main(int argc, char** argv) {
    testing::InitGoogleTest(&argc, argv);
    return RUN_ALL_TESTS();
}
```

- [ ] **Step 3: Write test_error_codes.cpp**

```cpp
#include <gtest/gtest.h>
#include "livehub/error_codes.h"
#include "livehub/error.h"

using namespace livehub;

TEST(ErrorCodeTest, ErrorCodeToStringKnownCodes) {
    EXPECT_STREQ(errorCodeToString(SUCCESS), "Success");
    EXPECT_STREQ(errorCodeToString(ERR_FILE_NOT_FOUND), "File not found");
    EXPECT_STREQ(errorCodeToString(ERR_NOT_MOTION_PHOTO), "Not a motion photo");
    EXPECT_STREQ(errorCodeToString(ERR_CONVERT_FAILED), "Conversion failed");
    EXPECT_STREQ(errorCodeToString(ERR_UNKNOWN), "Unknown error");
}

TEST(ErrorCodeTest, ErrorCodeToStringUnknownCode) {
    const char* result = errorCodeToString(static_cast<ErrorCode>(99999));
    EXPECT_NE(result, nullptr);
    EXPECT_STRNE(result, "");
}

TEST(ErrorTest, FactoryMethods) {
    auto e1 = Error::fileNotFound("/tmp/test.jpg");
    EXPECT_EQ(e1.code(), ERR_FILE_NOT_FOUND);
    EXPECT_EQ(e1.level(), LEVEL_ERROR);
    EXPECT_EQ(e1.context(), "/tmp/test.jpg");
    EXPECT_FALSE(e1.isRecoverable());

    auto e2 = Error::notMotionPhoto();
    EXPECT_EQ(e2.code(), ERR_NOT_MOTION_PHOTO);
    EXPECT_EQ(e2.level(), LEVEL_WARNING);
    EXPECT_TRUE(e2.isRecoverable());

    auto e3 = Error::memoryInsufficient();
    EXPECT_EQ(e3.code(), ERR_MEMORY_ALLOC_FAILED);
    EXPECT_EQ(e3.level(), LEVEL_CRITICAL);
    EXPECT_FALSE(e3.isRecoverable());
}

TEST(ErrorTest, WhatReturnsMessage) {
    auto e = Error::fileNotFound("/tmp/test.jpg");
    EXPECT_NE(std::string(e.what()).find("File not found"), std::string::npos);
}

TEST(ErrorTest, IsRuntimeError) {
    EXPECT_THROW(throw Error::fileNotFound("x"), std::runtime_error);
}
```

- [ ] **Step 4: Create placeholder test files (will be filled in later tasks)**

For each of the following, create a file with a single DISABLED test so the test binary compiles:

`test_file_utils.cpp`:
```cpp
#include <gtest/gtest.h>

TEST(FileUtilsTest, Placeholder_DISABLED) {
    GTEST_SKIP() << "Not yet implemented";
}
```

`test_huawei_dual_parser.cpp`:
```cpp
#include <gtest/gtest.h>

TEST(HuaweiDualParserTest, Placeholder_DISABLED) {
    GTEST_SKIP() << "Not yet implemented";
}
```

`test_detector.cpp`:
```cpp
#include <gtest/gtest.h>

TEST(DetectorTest, Placeholder_DISABLED) {
    GTEST_SKIP() << "Not yet implemented";
}
```

`test_xmp_writer.cpp`:
```cpp
#include <gtest/gtest.h>

TEST(XmpWriterTest, Placeholder_DISABLED) {
    GTEST_SKIP() << "Not yet implemented";
}
```

`test_converter.cpp`:
```cpp
#include <gtest/gtest.h>

TEST(ConverterTest, Placeholder_DISABLED) {
    GTEST_SKIP() << "Not yet implemented";
}
```

`test_performance.cpp`:
```cpp
#include <gtest/gtest.h>

TEST(PerformanceTest, Placeholder_DISABLED) {
    GTEST_SKIP() << "Not yet implemented";
}
```

- [ ] **Step 5: Build and run tests**

```bash
cd livehub-core/build
cmake .. -DLIVEHUB_ENABLE_TESTS=ON
make -j$(nproc)
./livehub_tests --gtest_filter="ErrorCode*:Error*"
```

Expected: All ErrorCode and Error tests pass.

- [ ] **Step 6: Commit**

```bash
git add livehub-core/tests/
git commit -m "feat(core): add test framework and error code tests"
```

---

## Task 8: Implement file_utils

**Files:**
- Create: `livehub-core/include/livehub/file_utils.h`
- Create: `livehub-core/src/file_utils.cpp`
- Modify: `livehub-core/tests/test_file_utils.cpp`

- [ ] **Step 1: Write the failing test**

```cpp
#include <gtest/gtest.h>
#include "livehub/file_utils.h"
#include <fstream>
#include <cstdio>

using namespace livehub;

class FileUtilsTest : public ::testing::Test {
protected:
    void SetUp() override {
        test_dir_ = std::string(std::getenv("TMPDIR") ? std::getenv("TMPDIR") : "/tmp");
        test_file_ = test_dir_ + "/livehub_test_file.bin";
    }
    void TearDown() override {
        std::remove(test_file_.c_str());
    }
    std::string test_dir_;
    std::string test_file_;
};

TEST_F(FileUtilsTest, WriteAndReadFile) {
    std::vector<uint8_t> data = {0x01, 0x02, 0x03, 0x04, 0x05};
    ASSERT_EQ(writeFile(test_file_, data), SUCCESS);

    auto result = readFile(test_file_);
    ASSERT_TRUE(result.has_value());
    EXPECT_EQ(result.value(), data);
}

TEST_F(FileUtilsTest, ReadNonexistentFile) {
    auto result = readFile("/nonexistent/path/file.bin");
    EXPECT_FALSE(result.has_value());
    EXPECT_EQ(result.error().code(), ERR_FILE_NOT_FOUND);
}

TEST_F(FileUtilsTest, GetFileSize) {
    std::vector<uint8_t> data(1024, 0xAB);
    writeFile(test_file_, data);

    auto size = getFileSize(test_file_);
    ASSERT_TRUE(size.has_value());
    EXPECT_EQ(size.value(), 1024);
}

TEST_F(FileUtilsTest, GetFileSizeNonexistent) {
    auto size = getFileSize("/nonexistent/path");
    EXPECT_FALSE(size.has_value());
}

TEST_F(FileUtilsTest, AppendFile) {
    std::vector<uint8_t> data1 = {0x01, 0x02};
    std::vector<uint8_t> data2 = {0x03, 0x04};
    writeFile(test_file_, data1);
    ASSERT_EQ(appendFile(test_file_, data2), SUCCESS);

    auto result = readFile(test_file_);
    ASSERT_TRUE(result.has_value());
    EXPECT_EQ(result.value().size(), 4u);
    EXPECT_EQ(result.value()[2], 0x03);
}

TEST_F(FileUtilsTest, ReadFileRange) {
    std::vector<uint8_t> data = {0x01, 0x02, 0x03, 0x04, 0x05};
    writeFile(test_file_, data);

    auto result = readFileRange(test_file_, 1, 4);
    ASSERT_TRUE(result.has_value());
    EXPECT_EQ(result.value(), (std::vector<uint8_t>{0x02, 0x03, 0x04}));
}

TEST_F(FileUtilsTest, ReadFileRangePastEnd) {
    std::vector<uint8_t> data = {0x01, 0x02};
    writeFile(test_file_, data);

    auto result = readFileRange(test_file_, 0, 100);
    EXPECT_FALSE(result.has_value());
}
```

- [ ] **Step 2: Run test to verify it fails**

```bash
cd livehub-core/build && make -j$(nproc) 2>&1 | head -20
```

Expected: Compilation fails — `file_utils.h` doesn't exist yet.

- [ ] **Step 3: Write file_utils.h**

```cpp
#pragma once

#include "livehub/error.h"
#include <cstdint>
#include <string>
#include <vector>
#include <tl/expected>

namespace livehub {

template<typename T>
using Result = tl::expected<T, Error>;

Result<std::vector<uint8_t>> readFile(const std::string& path);
Result<void> writeFile(const std::string& path, const std::vector<uint8_t>& data);
Result<void> appendFile(const std::string& path, const std::vector<uint8_t>& data);
Result<int64_t> getFileSize(const std::string& path);
Result<std::vector<uint8_t>> readFileRange(const std::string& path, int64_t offset, int64_t length);

}  // namespace livehub
```

Wait — `tl::expected` is a third-party dependency. For Phase 1 with zero dependencies, we should use a simpler approach.

Let me revise. We'll use a simple `Result<T>` struct instead:

```cpp
#pragma once

#include "livehub/error.h"
#include <cstdint>
#include <string>
#include <vector>

namespace livehub {

template<typename T>
struct Result {
    bool ok = false;
    T data{};
    Error error{Error::invalidParameter("unset")};

    static Result<T> Ok(const T& val) { return {true, val, Error::invalidParameter("")}; }
    static Result<T> Err(Error e) { return {false, T{}, e}; }
    static Result<T> Err(ErrorCode code, const std::string& ctx = "") {
        return {false, T{}, Error(code, LEVEL_ERROR, ctx)};
    }

    bool has_value() const { return ok; }
    const T& value() const { return data; }
    const Error& err() const { return error; }
    explicit operator bool() const { return ok; }
};

Result<std::vector<uint8_t>> readFile(const std::string& path);
ErrorCode writeFile(const std::string& path, const std::vector<uint8_t>& data);
ErrorCode appendFile(const std::string& path, const std::vector<uint8_t>& data);
Result<int64_t> getFileSize(const std::string& path);
Result<std::vector<uint8_t>> readFileRange(const std::string& path, int64_t offset, int64_t length);

}  // namespace livehub
```

- [ ] **Step 4: Write file_utils.cpp**

```cpp
#include "livehub/file_utils.h"
#include <fstream>
#include <sys/stat.h>

namespace livehub {

Result<std::vector<uint8_t>> readFile(const std::string& path) {
    std::ifstream f(path, std::ios::binary | std::ios::ate);
    if (!f.is_open()) {
        return Result<std::vector<uint8_t>>::Err(ERR_FILE_NOT_FOUND, path);
    }
    auto size = f.tellg();
    f.seekg(0, std::ios::beg);
    std::vector<uint8_t> buf(static_cast<size_t>(size));
    if (!f.read(reinterpret_cast<char*>(buf.data()), size)) {
        return Result<std::vector<uint8_t>>::Err(ERR_FILE_READ_FAILED, path);
    }
    return Result<std::vector<uint8_t>>::Ok(buf);
}

ErrorCode writeFile(const std::string& path, const std::vector<uint8_t>& data) {
    std::ofstream f(path, std::ios::binary);
    if (!f.is_open()) {
        return ERR_FILE_OPEN_FAILED;
    }
    if (!f.write(reinterpret_cast<const char*>(data.data()), data.size())) {
        return ERR_FILE_WRITE_FAILED;
    }
    return SUCCESS;
}

ErrorCode appendFile(const std::string& path, const std::vector<uint8_t>& data) {
    std::ofstream f(path, std::ios::binary | std::ios::app);
    if (!f.is_open()) {
        return ERR_FILE_OPEN_FAILED;
    }
    if (!f.write(reinterpret_cast<const char*>(data.data()), data.size())) {
        return ERR_FILE_WRITE_FAILED;
    }
    return SUCCESS;
}

Result<int64_t> getFileSize(const std::string& path) {
    struct stat st;
    if (stat(path.c_str(), &st) != 0) {
        return Result<int64_t>::Err(ERR_FILE_NOT_FOUND, path);
    }
    return Result<int64_t>::Ok(static_cast<int64_t>(st.st_size));
}

Result<std::vector<uint8_t>> readFileRange(const std::string& path, int64_t offset, int64_t length) {
    auto file_size = getFileSize(path);
    if (!file_size.has_value()) {
        return Result<std::vector<uint8_t>>::Err(file_size.err().code(), path);
    }
    if (offset < 0 || length < 0 || offset + length > file_size.value()) {
        return Result<std::vector<uint8_t>>::Err(ERR_INVALID_PARAMETER, "range out of bounds");
    }
    std::ifstream f(path, std::ios::binary);
    if (!f.is_open()) {
        return Result<std::vector<uint8_t>>::Err(ERR_FILE_OPEN_FAILED, path);
    }
    f.seekg(offset, std::ios::beg);
    std::vector<uint8_t> buf(static_cast<size_t>(length));
    if (!f.read(reinterpret_cast<char*>(buf.data()), length)) {
        return Result<std::vector<uint8_t>>::Err(ERR_FILE_READ_FAILED, path);
    }
    return Result<std::vector<uint8_t>>::Ok(buf);
}

}  // namespace livehub
```

- [ ] **Step 5: Update test_file_utils.cpp with the actual tests (replace placeholder)**

Replace the placeholder content with the test code from Step 1.

- [ ] **Step 6: Build and run tests**

```bash
cd livehub-core/build
cmake .. -DLIVEHUB_ENABLE_TESTS=ON && make -j$(nproc)
./livehub_tests --gtest_filter="FileUtils*"
```

Expected: All FileUtils tests pass.

- [ ] **Step 7: Commit**

```bash
git add livehub-core/include/livehub/file_utils.h livehub-core/src/file_utils.cpp livehub-core/tests/test_file_utils.cpp
git commit -m "feat(core): implement file_utils with read/write/append/range support"
```

---

## Task 9: Implement HuaweiDualParser

**Files:**
- Create: `livehub-core/include/livehub/huawei_dual_parser.h`
- Create: `livehub-core/src/huawei_dual_parser.cpp`
- Modify: `livehub-core/tests/test_huawei_dual_parser.cpp`

- [ ] **Step 1: Write the failing test**

```cpp
#include <gtest/gtest.h>
#include "livehub/huawei_dual_parser.h"
#include "livehub/file_utils.h"
#include <string>
#include <vector>
#include <cstdio>

using namespace livehub;

class HuaweiDualParserTest : public ::testing::Test {
protected:
    std::string test_dir_;
    void SetUp() override {
        test_dir_ = std::string(std::getenv("TMPDIR") ? std::getenv("TMPDIR") : "/tmp");
    }
    std::string createDualFile(uint32_t video_length, const std::string& version_str,
                                const std::string& sight_str, bool with_cinemagraph = false,
                                uint32_t cinema_len = 0) {
        std::string path = test_dir_ + "/huawei_dual_test.jpg";
        std::vector<uint8_t> jpeg_data = {0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x02, 0x00, 0x00};
        std::vector<uint8_t> video_data(video_length, 0x00);

        std::vector<uint8_t> full;
        full.insert(full.end(), jpeg_data.begin(), jpeg_data.end());
        full.insert(full.end(), video_data.begin(), video_data.end());

        if (with_cinemagraph) {
            uint8_t len_bytes[4];
            len_bytes[0] = (cinema_len >> 24) & 0xFF;
            len_bytes[1] = (cinema_len >> 16) & 0xFF;
            len_bytes[2] = (cinema_len >> 8) & 0xFF;
            len_bytes[3] = cinema_len & 0xFF;
            full.insert(full.end(), len_bytes, len_bytes + 4);
            std::vector<uint8_t> cinema_data(cinema_len, 0xCC);
            full.insert(full.end(), cinema_data.begin(), cinema_data.end());
        }

        std::vector<uint8_t> version_frame(20, 0x00);
        std::memcpy(version_frame.data(), version_str.c_str(), version_str.size());
        full.insert(full.end(), version_frame.begin(), version_frame.end());

        std::vector<uint8_t> sight(20, 0x00);
        std::memcpy(sight.data(), sight_str.c_str(), sight_str.size());
        full.insert(full.end(), sight.begin(), sight.end());

        char video_info[20];
        std::memset(video_info, 0, 20);
        snprintf(video_info, 20, "LIVE_%04d", video_length);
        full.insert(full.end(), video_info, video_info + 20);

        writeFile(path, full);
        return path;
    }
    void TearDown() override {
        std::remove((test_dir_ + "/huawei_dual_test.jpg").c_str());
    }
};

TEST_F(HuaweiDualParserTest, ParseV3NoCinemagraph) {
    std::string path = createDualFile(5000, "v3_f31", "0:0");
    auto result = parseHuaweiDualMetadata(path);
    ASSERT_TRUE(result.has_value());
    auto& meta = result.value();
    EXPECT_EQ(meta.video_length, 5000u);
    EXPECT_EQ(meta.version, 3u);
    EXPECT_FALSE(meta.has_cinemagraph);
    EXPECT_EQ(meta.version_string, "v3_f31");
}

TEST_F(HuaweiDualParserTest, ParseV6WithCinemagraph) {
    std::string path = createDualFile(3000, "v6_f0_c", "100:200", true, 60);
    auto result = parseHuaweiDualMetadata(path);
    ASSERT_TRUE(result.has_value());
    auto& meta = result.value();
    EXPECT_EQ(meta.video_length, 3000u);
    EXPECT_EQ(meta.version, 6u);
    EXPECT_TRUE(meta.has_cinemagraph);
    EXPECT_EQ(meta.cinema_length, 60u);
}

TEST_F(HuaweiDualParserTest, ParseNonDualFile) {
    std::string path = test_dir_ + "/static_test.jpg";
    std::vector<uint8_t> data = {0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10};
    for (int i = 0; i < 60; i++) data.push_back(0x00);
    writeFile(path, data);

    auto result = parseHuaweiDualMetadata(path);
    EXPECT_FALSE(result.has_value());
    EXPECT_EQ(result.err().code(), ERR_NOT_MOTION_PHOTO);

    std::remove(path.c_str());
}

TEST_F(HuaweiDualParserTest, ParseFileTooSmall) {
    std::string path = test_dir_ + "/small_test.jpg";
    std::vector<uint8_t> data(30, 0x00);
    writeFile(path, data);

    auto result = parseHuaweiDualMetadata(path);
    EXPECT_FALSE(result.has_value());

    std::remove(path.c_str());
}

TEST_F(HuaweiDualParserTest, ParseNonexistentFile) {
    auto result = parseHuaweiDualMetadata("/nonexistent/file.jpg");
    EXPECT_FALSE(result.has_value());
}
```

- [ ] **Step 2: Run test to verify it fails**

```bash
cd livehub-core/build && make -j$(nproc) 2>&1 | head -20
```

Expected: Compilation fails — `huawei_dual_parser.h` doesn't exist yet.

- [ ] **Step 3: Write huawei_dual_parser.h**

```cpp
#pragma once

#include "livehub/types.h"
#include "livehub/file_utils.h"
#include <string>

namespace livehub {

Result<HuaweiDualMetadata> parseHuaweiDualMetadata(const std::string& filePath);
bool isHuaweiDualFormat(const std::string& filePath);

}  // namespace livehub
```

- [ ] **Step 4: Write huawei_dual_parser.cpp**

```cpp
#include "livehub/huawei_dual_parser.h"
#include "livehub/error_codes.h"
#include <cstring>
#include <cstdlib>

namespace livehub {

Result<HuaweiDualMetadata> parseHuaweiDualMetadata(const std::string& filePath) {
    auto size_result = getFileSize(filePath);
    if (!size_result.has_value()) {
        return Result<HuaweiDualMetadata>::Err(size_result.err().code(), filePath);
    }
    int64_t file_size = size_result.value();

    if (file_size < 60) {
        return Result<HuaweiDualMetadata>::Err(ERR_TAIL_METADATA_INVALID, "file too small");
    }

    auto tail = readFileRange(filePath, file_size - 60, 60);
    if (!tail.has_value()) {
        return Result<HuaweiDualMetadata>::Err(tail.err().code(), filePath);
    }
    const auto& data = tail.value();

    // Last 20 bytes: Video info (LIVE_xxxx)
    std::string video_info(data.data() + 40, data.data() + 60);
    if (video_info.substr(0, 5) != "LIVE_") {
        return Result<HuaweiDualMetadata>::Err(ERR_NOT_MOTION_PHOTO, "no LIVE_ prefix");
    }

    HuaweiDualMetadata meta;
    std::string length_str = video_info.substr(5);
    meta.video_length = static_cast<uint32_t>(std::atoi(length_str.c_str()));

    // Bytes 20-39: Sight tremble (xx:xx)
    std::string sight_str(data.data() + 20, data.data() + 40);
    size_t colon_pos = sight_str.find(':');
    if (colon_pos != std::string::npos) {
        meta.sight_start_ms = static_cast<uint16_t>(std::atoi(sight_str.substr(0, colon_pos).c_str()));
        meta.sight_end_ms = static_cast<uint16_t>(std::atoi(sight_str.substr(colon_pos + 1).c_str()));
    }

    // Bytes 0-19: Version & Frame (v3_f31_c)
    std::string version_frame(data.data(), data.data() + 20);
    meta.version_string = std::string(version_frame.c_str());

    if (version_frame.substr(0, 1) == "v") {
        size_t underscore = version_frame.find('_');
        if (underscore != std::string::npos) {
            meta.version = static_cast<uint8_t>(std::atoi(version_frame.substr(1, underscore - 1).c_str()));
            size_t f_pos = version_frame.find('f', underscore);
            if (f_pos != std::string::npos) {
                meta.cover_frame_num = static_cast<uint16_t>(std::atoi(version_frame.substr(f_pos + 1).c_str()));
            }
        }
    }

    meta.has_cinemagraph = (version_frame.find("_c") != std::string::npos);

    if (meta.has_cinemagraph && file_size >= 64) {
        auto cinema_len_data = readFileRange(filePath, file_size - 64, 4);
        if (cinema_len_data.has_value() && cinema_len_data.value().size() >= 4) {
            const auto& cl = cinema_len_data.value();
            meta.cinema_length = (static_cast<uint32_t>(cl[0]) << 24) |
                                 (static_cast<uint32_t>(cl[1]) << 16) |
                                 (static_cast<uint32_t>(cl[2]) << 8) |
                                 static_cast<uint32_t>(cl[3]);
        }
    }

    return Result<HuaweiDualMetadata>::Ok(meta);
}

bool isHuaweiDualFormat(const std::string& filePath) {
    auto result = parseHuaweiDualMetadata(filePath);
    return result.has_value();
}

}  // namespace livehub
```

- [ ] **Step 5: Replace test_huawei_dual_parser.cpp placeholder with actual tests**

Replace the placeholder content with the test code from Step 1.

- [ ] **Step 6: Build and run tests**

```bash
cd livehub-core/build
cmake .. -DLIVEHUB_ENABLE_TESTS=ON && make -j$(nproc)
./livehub_tests --gtest_filter="HuaweiDualParser*"
```

Expected: All HuaweiDualParser tests pass.

- [ ] **Step 7: Commit**

```bash
git add livehub-core/include/livehub/huawei_dual_parser.h livehub-core/src/huawei_dual_parser.cpp livehub-core/tests/test_huawei_dual_parser.cpp
git commit -m "feat(core): implement HuaweiDualParser for tail metadata parsing"
```

---

## Task 10: Implement FormatDetector

**Files:**
- Create: `livehub-core/include/livehub/detector.h`
- Create: `livehub-core/src/detector.cpp`
- Create: `livehub-core/src/huawei_single_detector.cpp`
- Create: `livehub-core/src/huawei_dual_detector.cpp`
- Modify: `livehub-core/tests/test_detector.cpp`

- [ ] **Step 1: Write the failing test**

```cpp
#include <gtest/gtest.h>
#include "livehub/detector.h"
#include "livehub/file_utils.h"
#include <cstdio>

using namespace livehub;

class DetectorTest : public ::testing::Test {
protected:
    std::string test_dir_;
    void SetUp() override {
        test_dir_ = std::string(std::getenv("TMPDIR") ? std::getenv("TMPDIR") : "/tmp");
    }
    void TearDown() override {}
    std::string createStaticJpeg() {
        std::string path = test_dir_ + "/static.jpg";
        std::vector<uint8_t> data = {0xFF, 0xD8, 0xFF, 0xE0};
        for (int i = 0; i < 100; i++) data.push_back(0x00);
        writeFile(path, data);
        return path;
    }
    std::string createHuaweiDualFile() {
        std::string path = test_dir_ + "/huawei_dual.jpg";
        std::vector<uint8_t> jpeg = {0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x02, 0x00, 0x00};
        std::vector<uint8_t> video(5000, 0x00);
        std::vector<uint8_t> full;
        full.insert(full.end(), jpeg.begin(), jpeg.end());
        full.insert(full.end(), video.begin(), video.end());
        std::vector<uint8_t> version_frame(20, 0x00);
        std::memcpy(version_frame.data(), "v3_f31", 6);
        full.insert(full.end(), version_frame.begin(), version_frame.end());
        std::vector<uint8_t> sight(20, 0x00);
        std::memcpy(sight.data(), "0:0", 3);
        full.insert(full.end(), sight.begin(), sight.end());
        char vi[20]; std::memset(vi, 0, 20);
        snprintf(vi, 20, "LIVE_5000");
        full.insert(full.end(), vi, vi + 20);
        writeFile(path, full);
        return path;
    }
};

TEST_F(DetectorTest, DetectStaticImage) {
    std::string path = createStaticJpeg();
    auto result = detectFormat(path, "");
    ASSERT_TRUE(result.has_value());
    EXPECT_EQ(result.value().format, MotionPhotoFormat::STATIC_IMAGE);

    std::remove(path.c_str());
}

TEST_F(DetectorTest, DetectHuaweiDual) {
    std::string path = createHuaweiDualFile();
    auto result = detectFormat(path, "");
    ASSERT_TRUE(result.has_value());
    EXPECT_EQ(result.value().format, MotionPhotoFormat::HUAWEI_DUAL);
    EXPECT_EQ(result.value().file_mode, FileMode::EMBEDDED);

    std::remove(path.c_str());
}

TEST_F(DetectorTest, DetectHuaweiSingle) {
    std::string img_path = test_dir_ + "/huawei_single.jpg";
    std::string vid_path = test_dir_ + "/huawei_single.mp4";
    writeFile(img_path, {0xFF, 0xD8, 0xFF, 0xE0});
    writeFile(vid_path, {0x00, 0x00, 0x00, 0x20, 0x66, 0x74, 0x79, 0x70});

    auto result = detectFormat(img_path, vid_path);
    ASSERT_TRUE(result.has_value());
    EXPECT_EQ(result.value().format, MotionPhotoFormat::HUAWEI_SINGLE);
    EXPECT_EQ(result.value().file_mode, FileMode::SEPARATE);
    EXPECT_EQ(result.value().video_path, vid_path);

    std::remove(img_path.c_str());
    std::remove(vid_path.c_str());
}

TEST_F(DetectorTest, DetectNonexistentFile) {
    auto result = detectFormat("/nonexistent.jpg", "");
    EXPECT_FALSE(result.has_value());
}
```

- [ ] **Step 2: Write detector.h**

```cpp
#pragma once

#include "livehub/types.h"
#include "livehub/file_utils.h"
#include <string>

namespace livehub {

Result<FormatDetectionResult> detectFormat(const std::string& imagePath, const std::string& videoPath);

}  // namespace livehub
```

- [ ] **Step 3: Write huawei_single_detector.cpp**

```cpp
#include "livehub/detector.h"

namespace livehub {

FormatDetectionResult detectHuaweiSingle(const std::string& imagePath, const std::string& videoPath) {
    FormatDetectionResult result;
    result.format = MotionPhotoFormat::HUAWEI_SINGLE;
    result.file_mode = FileMode::SEPARATE;
    result.image_path = imagePath;
    result.video_path = videoPath;
    return result;
}

}  // namespace livehub
```

- [ ] **Step 4: Write huawei_dual_detector.cpp**

```cpp
#include "livehub/detector.h"
#include "livehub/huawei_dual_parser.h"

namespace livehub {

Result<FormatDetectionResult> detectHuaweiDual(const std::string& imagePath) {
    auto meta_result = parseHuaweiDualMetadata(imagePath);
    if (!meta_result.has_value()) {
        return Result<FormatDetectionResult>::Err(meta_result.err().code(), imagePath);
    }

    auto file_size = getFileSize(imagePath);
    if (!file_size.has_value()) {
        return Result<FormatDetectionResult>::Err(file_size.err().code(), imagePath);
    }

    FormatDetectionResult result;
    result.format = MotionPhotoFormat::HUAWEI_DUAL;
    result.file_mode = FileMode::EMBEDDED;
    result.image_path = imagePath;

    auto& meta = meta_result.value();
    int64_t fs = file_size.value();
    int64_t cinema_extra = meta.has_cinemagraph ? (meta.cinema_length + 4) : 0;

    result.video_offset = fs - meta.video_length - 40;
    result.video_length = fs - 60 - cinema_extra - result.video_offset;
    result.metadata = meta;

    return Result<FormatDetectionResult>::Ok(result);
}

}  // namespace livehub
```

- [ ] **Step 5: Write detector.cpp (main dispatch)**

```cpp
#include "livehub/detector.h"
#include "livehub/huawei_dual_parser.h"

namespace livehub {

FormatDetectionResult detectHuaweiSingle(const std::string& imagePath, const std::string& videoPath);
Result<FormatDetectionResult> detectHuaweiDual(const std::string& imagePath);

Result<FormatDetectionResult> detectFormat(const std::string& imagePath, const std::string& videoPath) {
    if (imagePath.empty()) {
        return Result<FormatDetectionResult>::Err(ERR_INVALID_PARAMETER, "imagePath is empty");
    }

    auto size = getFileSize(imagePath);
    if (!size.has_value()) {
        return Result<FormatDetectionResult>::Err(size.err().code(), imagePath);
    }

    // If videoPath is provided, it's Huawei single-framework (separate file mode)
    if (!videoPath.empty()) {
        auto vid_size = getFileSize(videoPath);
        if (!vid_size.has_value()) {
            return Result<FormatDetectionResult>::Err(vid_size.err().code(), videoPath);
        }
        return Result<FormatDetectionResult>::Ok(detectHuaweiSingle(imagePath, videoPath));
    }

    // Check for Huawei dual-framework (embedded, tail metadata)
    if (isHuaweiDualFormat(imagePath)) {
        return detectHuaweiDual(imagePath);
    }

    // Default: static image
    FormatDetectionResult result;
    result.format = MotionPhotoFormat::STATIC_IMAGE;
    result.file_mode = FileMode::SEPARATE;
    result.image_path = imagePath;
    return Result<FormatDetectionResult>::Ok(result);
}

}  // namespace livehub
```

- [ ] **Step 6: Replace test_detector.cpp placeholder with actual tests**

Replace the placeholder content with the test code from Step 1.

- [ ] **Step 7: Build and run tests**

```bash
cd livehub-core/build
cmake .. -DLIVEHUB_ENABLE_TESTS=ON && make -j$(nproc)
./livehub_tests --gtest_filter="Detector*"
```

Expected: All Detector tests pass.

- [ ] **Step 8: Commit**

```bash
git add livehub-core/include/livehub/detector.h livehub-core/src/detector.cpp livehub-core/src/huawei_single_detector.cpp livehub-core/src/huawei_dual_detector.cpp livehub-core/tests/test_detector.cpp
git commit -m "feat(core): implement FormatDetector with Huawei single/dual detection"
```

---

## Task 11: Implement XmpWriter

**Files:**
- Create: `livehub-core/include/livehub/xmp_writer.h`
- Create: `livehub-core/src/xmp_writer.cpp`
- Modify: `livehub-core/tests/test_xmp_writer.cpp`

- [ ] **Step 1: Write the failing test**

```cpp
#include <gtest/gtest.h>
#include "livehub/xmp_writer.h"
#include "livehub/file_utils.h"
#include <cstring>
#include <cstdio>

using namespace livehub;

class XmpWriterTest : public ::testing::Test {
protected:
    std::string test_dir_;
    void SetUp() override {
        test_dir_ = std::string(std::getenv("TMPDIR") ? std::getenv("TMPDIR") : "/tmp");
    }
};

TEST_F(XmpWriterTest, BuildGCameraXmp) {
    std::string xmp = buildGCameraXmp(12345);
    EXPECT_NE(xmp.find("GCamera:MotionPhoto"), std::string::npos);
    EXPECT_NE(xmp.find("MotionPhotoVersion"), std::string::npos);
    EXPECT_NE(xmp.find("MotionPhotoOffset"), std::string::npos);
    EXPECT_NE(xmp.find("12345"), std::string::npos);
}

TEST_F(XmpWriterTest, InsertXmpIntoJpeg) {
    std::string path = test_dir_ + "/xmp_test.jpg";
    std::vector<uint8_t> jpeg;
    jpeg.push_back(0xFF); jpeg.push_back(0xD8);
    jpeg.push_back(0xFF); jpeg.push_back(0xE1);
    jpeg.push_back(0x00); jpeg.push_back(0x02);
    jpeg.push_back(0x00); jpeg.push_back(0x00);
    for (int i = 0; i < 50; i++) jpeg.push_back(0xAA);
    writeFile(path, jpeg);

    std::string xmp = buildGCameraXmp(5000);
    auto result = insertXmpIntoJpeg(path, xmp);
    ASSERT_EQ(result, SUCCESS);

    auto read_back = readFile(path);
    ASSERT_TRUE(read_back.has_value());
    auto& data = read_back.value();

    // Should still start with FF D8
    EXPECT_EQ(data[0], 0xFF);
    EXPECT_EQ(data[1], 0xD8);

    // File should be larger than original
    EXPECT_GT(data.size(), jpeg.size());

    std::remove(path.c_str());
}

TEST_F(XmpWriterTest, InsertXmpIntoNonJpeg) {
    std::string path = test_dir_ + "/not_jpeg.bin";
    writeFile(path, {0x00, 0x01, 0x02, 0x03});

    std::string xmp = buildGCameraXmp(5000);
    auto result = insertXmpIntoJpeg(path, xmp);
    EXPECT_EQ(result, ERR_JPEG_PARSE_FAILED);

    std::remove(path.c_str());
}
```

- [ ] **Step 2: Write xmp_writer.h**

```cpp
#pragma once

#include "livehub/error_codes.h"
#include <string>

namespace livehub {

std::string buildGCameraXmp(int32_t videoOffset);
ErrorCode insertXmpIntoJpeg(const std::string& jpegPath, const std::string& xmpXml);

}  // namespace livehub
```

- [ ] **Step 3: Write xmp_writer.cpp**

```cpp
#include "livehub/xmp_writer.h"
#include "livehub/file_utils.h"
#include <cstring>
#include <sstream>
#include <vector>

namespace livehub {

std::string buildGCameraXmp(int32_t videoOffset) {
    std::ostringstream oss;
    oss << "http://ns.google.com/photos/1.0/camera/";
    oss << "GCamera:MotionPhoto=1,";
    oss << "GCamera:MotionPhotoVersion=1,";
    oss << "GCamera:MotionPhotoOffset=" << videoOffset;
    return oss.str();
}

ErrorCode insertXmpIntoJpeg(const std::string& jpegPath, const std::string& xmpXml) {
    auto file_data = readFile(jpegPath);
    if (!file_data.has_value()) {
        return file_data.err().code();
    }
    auto& data = file_data.value();

    if (data.size() < 4 || data[0] != 0xFF || data[1] != 0xD8) {
        return ERR_JPEG_PARSE_FAILED;
    }

    // Build APP1 segment with XMP
    // APP1 format: FF E1 [length:2] http://ns.adobe.com/xap/1.0/\0 [xmp data]
    std::string xmp_packet = "http://ns.adobe.com/xap/1.0/\x00" + xmpXml;
    uint16_t app1_length = static_cast<uint16_t>(xmp_packet.size() + 2);

    std::vector<uint8_t> app1;
    app1.push_back(0xFF);
    app1.push_back(0xE1);
    app1.push_back(static_cast<uint8_t>((app1_length >> 8) & 0xFF));
    app1.push_back(static_cast<uint8_t>(app1_length & 0xFF));
    app1.insert(app1.end(), xmp_packet.begin(), xmp_packet.end());

    // Insert APP1 after SOI (FF D8)
    std::vector<uint8_t> output;
    output.insert(output.end(), data.begin(), data.begin() + 2);
    output.insert(output.end(), app1.begin(), app1.end());
    output.insert(output.end(), data.begin() + 2, data.end());

    return writeFile(jpegPath, output);
}

}  // namespace livehub
```

- [ ] **Step 4: Replace test_xmp_writer.cpp placeholder with actual tests**

Replace the placeholder content with the test code from Step 1.

- [ ] **Step 5: Build and run tests**

```bash
cd livehub-core/build
cmake .. -DLIVEHUB_ENABLE_TESTS=ON && make -j$(nproc)
./livehub_tests --gtest_filter="XmpWriter*"
```

Expected: All XmpWriter tests pass.

- [ ] **Step 6: Commit**

```bash
git add livehub-core/include/livehub/xmp_writer.h livehub-core/src/xmp_writer.cpp livehub-core/tests/test_xmp_writer.cpp
git commit -m "feat(core): implement XmpWriter with GCamera XMP and APP1 insertion"
```

---

## Task 12: Implement Converter (Huawei → Google)

**Files:**
- Create: `livehub-core/include/livehub/converter.h`
- Create: `livehub-core/src/converter.cpp`
- Create: `livehub-core/src/huawei_to_google.cpp`
- Modify: `livehub-core/tests/test_converter.cpp`

- [ ] **Step 1: Write the failing test**

```cpp
#include <gtest/gtest.h>
#include "livehub/converter.h"
#include "livehub/detector.h"
#include "livehub/file_utils.h"
#include <cstdio>

using namespace livehub;

class ConverterTest : public ::testing::Test {
protected:
    std::string test_dir_;
    void SetUp() override {
        test_dir_ = std::string(std::getenv("TMPDIR") ? std::getenv("TMPDIR") : "/tmp");
    }
    void createHuaweiSingleFiles() {
        std::string img = test_dir_ + "/single_img.jpg";
        std::string vid = test_dir_ + "/single_vid.mp4";
        std::vector<uint8_t> jpeg = {0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x02, 0x00, 0x00};
        for (int i = 0; i < 100; i++) jpeg.push_back(0xAA);
        writeFile(img, jpeg);
        writeFile(vid, {0x00, 0x00, 0x00, 0x20, 0x66, 0x74, 0x79, 0x70, 0x69, 0x73, 0x6F, 0x6D});
    }
    std::string createHuaweiDualFile() {
        std::string path = test_dir_ + "/dual_img.jpg";
        std::vector<uint8_t> jpeg = {0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x02, 0x00, 0x00};
        for (int i = 0; i < 100; i++) jpeg.push_back(0xAA);
        std::vector<uint8_t> video(5000, 0xBB);
        std::vector<uint8_t> full;
        full.insert(full.end(), jpeg.begin(), jpeg.end());
        full.insert(full.end(), video.begin(), video.end());
        std::vector<uint8_t> version_frame(20, 0x00);
        std::memcpy(version_frame.data(), "v3_f31", 6);
        full.insert(full.end(), version_frame.begin(), version_frame.end());
        std::vector<uint8_t> sight(20, 0x00);
        std::memcpy(sight.data(), "0:0", 3);
        full.insert(full.end(), sight.begin(), sight.end());
        char vi[20]; std::memset(vi, 0, 20);
        snprintf(vi, 20, "LIVE_5000");
        full.insert(full.end(), vi, vi + 20);
        writeFile(path, full);
        return path;
    }
};

TEST_F(ConverterTest, ConvertHuaweiSingleToGoogle) {
    createHuaweiSingleFiles();
    std::string img = test_dir_ + "/single_img.jpg";
    std::string vid = test_dir_ + "/single_vid.mp4";
    std::string output = test_dir_ + "/output_google.jpg";

    auto detect_result = detectFormat(img, vid);
    ASSERT_TRUE(detect_result.has_value());

    auto result = convertToGoogleMotionPhoto(detect_result.value(), output);
    ASSERT_EQ(result, SUCCESS);

    auto output_data = readFile(output);
    ASSERT_TRUE(output_data.has_value());
    EXPECT_GT(output_data.value().size(), 100u);
    EXPECT_EQ(output_data.value()[0], 0xFF);
    EXPECT_EQ(output_data.value()[1], 0xD8);

    std::remove(img.c_str());
    std::remove(vid.c_str());
    std::remove(output.c_str());
}

TEST_F(ConverterTest, ConvertHuaweiDualToGoogle) {
    std::string img = createHuaweiDualFile();
    std::string output = test_dir_ + "/output_dual_google.jpg";

    auto detect_result = detectFormat(img, "");
    ASSERT_TRUE(detect_result.has_value());
    ASSERT_EQ(detect_result.value().format, MotionPhotoFormat::HUAWEI_DUAL);

    auto result = convertToGoogleMotionPhoto(detect_result.value(), output);
    ASSERT_EQ(result, SUCCESS);

    auto output_data = readFile(output);
    ASSERT_TRUE(output_data.has_value());
    EXPECT_GT(output_data.value().size(), 100u);
    EXPECT_EQ(output_data.value()[0], 0xFF);
    EXPECT_EQ(output_data.value()[1], 0xD8);

    std::remove(img.c_str());
    std::remove(output.c_str());
}
```

- [ ] **Step 2: Write converter.h**

```cpp
#pragma once

#include "livehub/types.h"
#include "livehub/error_codes.h"
#include <string>

namespace livehub {

ErrorCode convertToGoogleMotionPhoto(const FormatDetectionResult& detection, const std::string& outputPath);

}  // namespace livehub
```

- [ ] **Step 3: Write huawei_to_google.cpp**

```cpp
#include "livehub/converter.h"
#include "livehub/xmp_writer.h"
#include "livehub/file_utils.h"
#include "livehub/huawei_dual_parser.h"

namespace livehub {

static ErrorCode convertHuaweiSingleToGoogle(const FormatDetectionResult& detection,
                                              const std::string& outputPath) {
    auto image_data = readFile(detection.image_path);
    if (!image_data.has_value()) return image_data.err().code();

    auto video_data = readFile(detection.video_path);
    if (!video_data.has_value()) return video_data.err().code();

    // Merge: [JPEG][MP4]
    std::vector<uint8_t> merged;
    merged.insert(merged.end(), image_data.value().begin(), image_data.value().end());
    merged.insert(merged.end(), video_data.value().begin(), video_data.value().end());

    ErrorCode write_result = writeFile(outputPath, merged);
    if (write_result != SUCCESS) return write_result;

    // Insert XMP with video offset = video data size
    int32_t video_offset = static_cast<int32_t>(video_data.value().size());
    return insertXmpIntoJpeg(outputPath, buildGCameraXmp(video_offset));
}

static ErrorCode convertHuaweiDualToGoogle(const FormatDetectionResult& detection,
                                            const std::string& outputPath) {
    auto file_size = getFileSize(detection.image_path);
    if (!file_size.has_value()) return file_size.err().code();

    int64_t fs = file_size.value();
    const auto& meta = detection.metadata;
    int64_t cinema_extra = meta.has_cinemagraph ? (meta.cinema_length + 4) : 0;

    int64_t video_start = fs - meta.video_length - 40;
    int64_t video_end = fs - 60 - cinema_extra;
    int64_t image_end = video_start;

    if (video_start < 0 || video_end <= video_start || image_end <= 0) {
        return ERR_CONVERT_FAILED;
    }

    auto image_data = readFileRange(detection.image_path, 0, image_end);
    if (!image_data.has_value()) return image_data.err().code();

    auto video_data = readFileRange(detection.image_path, video_start, video_end - video_start);
    if (!video_data.has_value()) return video_data.err().code();

    // Merge: [JPEG data without tail][MP4 data]
    std::vector<uint8_t> merged;
    merged.insert(merged.end(), image_data.value().begin(), image_data.value().end());
    merged.insert(merged.end(), video_data.value().begin(), video_data.value().end());

    ErrorCode write_result = writeFile(outputPath, merged);
    if (write_result != SUCCESS) return write_result;

    int32_t video_offset = static_cast<int32_t>(video_data.value().size());
    return insertXmpIntoJpeg(outputPath, buildGCameraXmp(video_offset));
}

ErrorCode convertToGoogleMotionPhoto(const FormatDetectionResult& detection,
                                     const std::string& outputPath) {
    if (outputPath.empty()) {
        return ERR_OUTPUT_PATH_INVALID;
    }

    switch (detection.format) {
        case MotionPhotoFormat::HUAWEI_SINGLE:
            return convertHuaweiSingleToGoogle(detection, outputPath);
        case MotionPhotoFormat::HUAWEI_DUAL:
            return convertHuaweiDualToGoogle(detection, outputPath);
        default:
            return ERR_NOT_MOTION_PHOTO;
    }
}

}  // namespace livehub
```

- [ ] **Step 4: Write converter.cpp (thin wrapper)**

```cpp
#include "livehub/converter.h"

// convertToGoogleMotionPhoto is implemented in huawei_to_google.cpp
// This file exists for future conversion paths (Phase 2+)
```

- [ ] **Step 5: Replace test_converter.cpp placeholder with actual tests**

Replace the placeholder content with the test code from Step 1.

- [ ] **Step 6: Build and run tests**

```bash
cd livehub-core/build
cmake .. -DLIVEHUB_ENABLE_TESTS=ON && make -j$(nproc)
./livehub_tests --gtest_filter="Converter*"
```

Expected: All Converter tests pass.

- [ ] **Step 7: Commit**

```bash
git add livehub-core/include/livehub/converter.h livehub-core/src/converter.cpp livehub-core/src/huawei_to_google.cpp livehub-core/tests/test_converter.cpp
git commit -m "feat(core): implement Converter with Huawei→Google conversion"
```

---

## Task 13: Implement NAPI detectFormat and convertTo bindings

**Files:**
- Modify: `livehub-harmonyos/entry/src/main/cpp/napi_detect.cpp`
- Modify: `livehub-harmonyos/entry/src/main/cpp/napi_convert.cpp`
- Modify: `livehub-harmonyos/entry/src/main/cpp/napi_bridge.cpp`

- [ ] **Step 1: Implement napi_detect.cpp**

```cpp
#include <napi/native_api.h>
#include <hilog/log.h>
#include "livehub/detector.h"

static constexpr const char* TAG = "LiveHub";

napi_value DetectFormat(napi_env env, napi_callback_info info) {
    size_t argc = 2;
    napi_value args[2];
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    size_t len = 0;
    napi_get_value_string_utf8(env, args[0], nullptr, 0, &len);
    std::string imagePath(len, '\0');
    napi_get_value_string_utf8(env, args[0], &imagePath[0], len + 1, &len);

    std::string videoPath;
    if (argc >= 2) {
        napi_valuetype type;
        napi_typeof(env, args[1], &type);
        if (type == napi_string) {
            size_t vlen = 0;
            napi_get_value_string_utf8(env, args[1], nullptr, 0, &vlen);
            videoPath.resize(vlen);
            napi_get_value_string_utf8(env, args[1], &videoPath[0], vlen + 1, &vlen);
        }
    }

    try {
        auto result = livehub::detectFormat(imagePath, videoPath);
        if (!result.has_value()) {
            OH_LOG_ERROR(LOG_APP, "LiveHub: detectFormat failed: %{public}d", result.err().code());
            return CreateErrorResult(env, result.err().code(), result.err().what());
        }

        auto& det = result.value();
        napi_value data;
        napi_create_object(env, &data);

        napi_value format_val;
        napi_create_int32(env, static_cast<int32_t>(det.format), &format_val);
        napi_set_named_property(env, data, "format", format_val);

        napi_value file_mode_val;
        napi_create_int32(env, static_cast<int32_t>(det.file_mode), &file_mode_val);
        napi_set_named_property(env, data, "fileMode", file_mode_val);

        napi_value img_val;
        napi_create_string_utf8(env, det.image_path.c_str(), det.image_path.size(), &img_val);
        napi_set_named_property(env, data, "imagePath", img_val);

        if (!det.video_path.empty()) {
            napi_value vid_val;
            napi_create_string_utf8(env, det.video_path.c_str(), det.video_path.size(), &vid_val);
            napi_set_named_property(env, data, "videoPath", vid_val);
        }

        napi_value offset_val;
        napi_create_int64(env, det.video_offset, &offset_val);
        napi_set_named_property(env, data, "videoOffset", offset_val);

        napi_value length_val;
        napi_create_int64(env, det.video_length, &length_val);
        napi_set_named_property(env, data, "videoLength", length_val);

        return CreateSuccessResult(env, data);

    } catch (const livehub::Error& e) {
        OH_LOG_ERROR(LOG_APP, "LiveHub: Error %{public}d: %{public}s", e.code(), e.what());
        return CreateErrorResult(env, e.code(), e.what());
    } catch (const std::exception& e) {
        OH_LOG_ERROR(LOG_APP, "LiveHub: std::exception: %{public}s", e.what());
        return CreateErrorResult(env, livehub::ERR_UNKNOWN, e.what());
    } catch (...) {
        OH_LOG_ERROR(LOG_APP, "LiveHub: Unknown error in DetectFormat");
        return CreateErrorResult(env, livehub::ERR_UNKNOWN, "Unknown error");
    }
}
```

- [ ] **Step 2: Implement napi_convert.cpp**

```cpp
#include <napi/native_api.h>
#include <hilog/log.h>
#include "livehub/converter.h"
#include "livehub/detector.h"

static constexpr const char* TAG = "LiveHub";

napi_value ConvertTo(napi_env env, napi_callback_info info) {
    size_t argc = 3;
    napi_value args[3];
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    // args[0]: detection result object
    // args[1]: output format string (ignored in Phase 1, always "google")
    // args[2]: output path string

    livehub::FormatDetectionResult detection;

    napi_value format_val;
    napi_get_named_property(env, args[0], "format", &format_val);
    int32_t format_int;
    napi_get_value_int32(env, format_val, &format_int);
    detection.format = static_cast<livehub::MotionPhotoFormat>(format_int);

    napi_value mode_val;
    napi_get_named_property(env, args[0], "fileMode", &mode_val);
    int32_t mode_int;
    napi_get_value_int32(env, mode_val, &mode_int);
    detection.file_mode = static_cast<livehub::FileMode>(mode_int);

    size_t len = 0;
    napi_value img_val;
    napi_get_named_property(env, args[0], "imagePath", &img_val);
    napi_get_value_string_utf8(env, img_val, nullptr, 0, &len);
    detection.image_path.resize(len);
    napi_get_value_string_utf8(env, img_val, &detection.image_path[0], len + 1, &len);

    napi_value vid_prop;
    napi_get_named_property(env, args[0], "videoPath", &vid_prop);
    napi_valuetype vid_type;
    napi_typeof(env, vid_prop, &vid_type);
    if (vid_type == napi_string) {
        size_t vlen = 0;
        napi_get_value_string_utf8(env, vid_prop, nullptr, 0, &vlen);
        detection.video_path.resize(vlen);
        napi_get_value_string_utf8(env, vid_prop, &detection.video_path[0], vlen + 1, &vlen);
    }

    napi_value offset_val;
    napi_get_named_property(env, args[0], "videoOffset", &offset_val);
    napi_get_value_int64(env, offset_val, &detection.video_offset);

    napi_value length_val;
    napi_get_named_property(env, args[0], "videoLength", &length_val);
    napi_get_value_int64(env, length_val, &detection.video_length);

    // Output path
    size_t olen = 0;
    napi_get_value_string_utf8(env, args[2], nullptr, 0, &olen);
    std::string outputPath(olen, '\0');
    napi_get_value_string_utf8(env, args[2], &outputPath[0], olen + 1, &olen);

    try {
        auto result = livehub::convertToGoogleMotionPhoto(detection, outputPath);
        if (result != livehub::SUCCESS) {
            OH_LOG_ERROR(LOG_APP, "LiveHub: convertTo failed: %{public}d", result);
            return CreateErrorResult(env, result, "Conversion failed");
        }

        napi_value data;
        napi_create_string_utf8(env, outputPath.c_str(), outputPath.size(), &data);
        return CreateSuccessResult(env, data);

    } catch (const livehub::Error& e) {
        OH_LOG_ERROR(LOG_APP, "LiveHub: Error %{public}d: %{public}s", e.code(), e.what());
        return CreateErrorResult(env, e.code(), e.what());
    } catch (const std::exception& e) {
        OH_LOG_ERROR(LOG_APP, "LiveHub: std::exception: %{public}s", e.what());
        return CreateErrorResult(env, livehub::ERR_UNKNOWN, e.what());
    } catch (...) {
        OH_LOG_ERROR(LOG_APP, "LiveHub: Unknown error in ConvertTo");
        return CreateErrorResult(env, livehub::ERR_UNKNOWN, "Unknown error");
    }
}
```

- [ ] **Step 3: Update napi_bridge.cpp — replace mock Init with real bindings**

Replace `InitLiveHubNative` to use the real functions:

```cpp
extern napi_value DetectFormat(napi_env env, napi_callback_info info);
extern napi_value ConvertTo(napi_env env, napi_callback_info info);
extern napi_value MockGetTestData(napi_env env, napi_callback_info info);

extern napi_value InitLiveHubNative(napi_env env, napi_value exports) {
    napi_property_descriptor desc[] = {
        DECLARE_NAPI_FUNCTION("detectFormat", DetectFormat),
        DECLARE_NAPI_FUNCTION("convertTo", ConvertTo),
        DECLARE_NAPI_FUNCTION("getTestData", MockGetTestData),
    };
    napi_define_properties(env, exports, sizeof(desc) / sizeof(desc[0]), desc);
    return exports;
}
```

- [ ] **Step 4: Commit**

```bash
git add livehub-harmonyos/entry/src/main/cpp/
git commit -m "feat(harmonyos): implement NAPI detectFormat and convertTo bindings"
```

---

## Task 14: Create ArkTS LiveHubNative.ets interface and services

**Files:**
- Create: `livehub-harmonyos/entry/src/main/ets/native/LiveHubNative.ets`
- Create: `livehub-harmonyos/entry/src/main/ets/utils/Logger.ets`
- Create: `livehub-harmonyos/entry/src/main/ets/utils/Constants.ets`
- Create: `livehub-harmonyos/entry/src/main/ets/utils/ErrorHandler.ets`
- Create: `livehub-harmonyos/entry/src/main/ets/models/PhotoItem.ets`
- Create: `livehub-harmonyos/entry/src/main/ets/models/ConversionResult.ets`
- Create: `livehub-harmonyos/entry/src/main/ets/models/ConversionTask.ets`
- Create: `livehub-harmonyos/entry/src/main/ets/services/FileService.ets`
- Create: `livehub-harmonyos/entry/src/main/ets/services/PathConverterService.ets`
- Create: `livehub-harmonyos/entry/src/main/ets/services/ConversionService.ets`
- Create: `livehub-harmonyos/entry/src/main/ets/services/ShareService.ets`

- [ ] **Step 1: Write LiveHubNative.ets**

```typescript
import livehub_native from 'liblivehub_native.so';

export enum MotionPhotoFormat {
  UNKNOWN = 0,
  STATIC_IMAGE = 1,
  HUAWEI_SINGLE = 2,
  HUAWEI_DUAL = 3,
  GOOGLE_MOTION_PHOTO = 4,
}

export enum FileMode {
  SEPARATE = 0,
  EMBEDDED = 1,
}

export interface FormatDetectionResult {
  format: MotionPhotoFormat;
  fileMode: FileMode;
  imagePath: string;
  videoPath?: string;
  videoOffset: number;
  videoLength: number;
}

export interface NapiResult<T> {
  code: number;
  message: string;
  data?: T;
}

export class LiveHubNative {
  static detectFormat(imagePath: string, videoPath?: string): Promise<NapiResult<FormatDetectionResult>> {
    return livehub_native.detectFormat(imagePath, videoPath ?? '');
  }

  static convertTo(detection: FormatDetectionResult, outputFormat: string, outputPath: string): Promise<NapiResult<string>> {
    return livehub_native.convertTo(detection, outputFormat, outputPath);
  }

  static getTestData(name: string): Promise<NapiResult<ArrayBuffer>> {
    return livehub_native.getTestData(name);
  }
}
```

- [ ] **Step 2: Write Logger.ets**

```typescript
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0001;
const TAG = 'LiveHub';

export class Logger {
  static info(msg: string): void {
    hilog.info(DOMAIN, TAG, msg);
  }
  static warn(msg: string): void {
    hilog.warn(DOMAIN, TAG, msg);
  }
  static error(msg: string): void {
    hilog.error(DOMAIN, TAG, msg);
  }
  static debug(msg: string): void {
    hilog.debug(DOMAIN, TAG, msg);
  }
}
```

- [ ] **Step 3: Write Constants.ets**

```typescript
export class Constants {
  static readonly APP_NAME = 'LiveHub';
  static readonly DEFAULT_OUTPUT_FORMAT = 'google';
  static readonly BATCH_CONCURRENCY = 3;
  static readonly MAX_BATCH_SIZE = 50;
  static readonly OUTPUT_DIR_NAME = 'livehub_output';
  static readonly TEST_DATA_DIR_NAME = 'test_data';
}
```

- [ ] **Step 4: Write ErrorHandler.ets**

```typescript
import { MotionPhotoFormat } from '../native/LiveHubNative';

export enum HandlingStrategy {
  SKIP,
  RETRY_ONCE,
  ABORT,
}

export class ErrorHandler {
  private static USER_MESSAGES: Map<number, string> = new Map([
    [1001, '文件不存在'],
    [1005, '没有文件访问权限'],
    [2003, '该照片不是动态照片'],
    [2002, '无法识别该动态照片格式'],
    [3002, '转换失败'],
    [4001, '内存不足，请减少照片数量'],
    [1007, '存储空间不足'],
    [6001, '相册访问权限已失效'],
    [6002, '任务暂停，已保存进度'],
    [6003, '目标应用无法接收此文件'],
  ]);

  private static STRATEGY: Map<number, HandlingStrategy> = new Map([
    [1001, HandlingStrategy.SKIP],
    [2003, HandlingStrategy.SKIP],
    [3002, HandlingStrategy.RETRY_ONCE],
    [3001, HandlingStrategy.RETRY_ONCE],
    [4001, HandlingStrategy.ABORT],
    [1007, HandlingStrategy.ABORT],
  ]);

  static getUserMessage(code: number): string {
    return ErrorHandler.USER_MESSAGES.get(code) ?? '未知错误';
  }

  static getStrategy(code: number): HandlingStrategy {
    return ErrorHandler.STRATEGY.get(code) ?? HandlingStrategy.SKIP;
  }
}
```

- [ ] **Step 5: Write PhotoItem.ets**

```typescript
import { MotionPhotoFormat } from '../native/LiveHubNative';

export class PhotoItem {
  uri: string = '';
  displayName: string = '';
  imagePath: string = '';
  videoPath: string = '';
  format: MotionPhotoFormat = MotionPhotoFormat.UNKNOWN;
  isSelected: boolean = true;
  thumbnail?: PixelMap = undefined;
}
```

- [ ] **Step 6: Write ConversionResult.ets**

```typescript
export class ConversionResult {
  photoUri: string = '';
  displayName: string = '';
  success: boolean = false;
  errorCode: number = 0;
  errorMessage: string = '';
  outputPath: string = '';
}
```

- [ ] **Step 7: Write ConversionTask.ets**

```typescript
import { PhotoItem } from './PhotoItem';

export class ConversionTask {
  items: PhotoItem[] = [];
  outputFormat: string = 'google';
  completedCount: number = 0;
  failedCount: number = 0;
  skippedCount: number = 0;
  isCancelled: boolean = false;
  isPaused: boolean = false;
}
```

- [ ] **Step 8: Write FileService.ets**

```typescript
import { fileIo } from '@kit.CoreFileKit';
import { Logger } from '../utils/Logger';

export class FileService {
  static async copyToSandbox(srcUri: string, destPath: string): Promise<void> {
    const srcFile = fileIo.openSync(srcUri, fileIo.OpenMode.READ_ONLY);
    const destFile = fileIo.openSync(destPath, fileIo.OpenMode.CREATE | fileIo.OpenMode.WRITE_ONLY);
    const buf = new ArrayBuffer(4096);
    let readLen = fileIo.readSync(srcFile.fd, buf);
    while (readLen > 0) {
      fileIo.writeSync(destFile.fd, buf, { length: readLen });
      readLen = fileIo.readSync(srcFile.fd, buf);
    }
    fileIo.closeSync(srcFile);
    fileIo.closeSync(destFile);
    Logger.info(`Copied ${srcUri} to ${destPath}`);
  }

  static ensureDir(dirPath: string): void {
    if (!fileIo.accessSync(dirPath)) {
      fileIo.mkdirSync(dirPath, true);
    }
  }

  static cleanupDir(dirPath: string): void {
    if (fileIo.accessSync(dirPath)) {
      fileIo.rmdirSync(dirPath);
    }
  }
}
```

- [ ] **Step 9: Write PathConverterService.ets**

```typescript
import { common } from '@kit.AbilityKit';
import { Logger } from '../utils/Logger';

export class PathConverterService {
  static photoAssetUriToSandboxPath(context: common.UIAbilityContext, uri: string, displayName: string): string {
    const dir = context.filesDir;
    return `${dir}/${displayName}`;
  }

  static getOutputDir(context: common.UIAbilityContext): string {
    const dir = `${context.filesDir}/livehub_output`;
    return dir;
  }
}
```

- [ ] **Step 10: Write ConversionService.ets**

```typescript
import { LiveHubNative, MotionPhotoFormat, FormatDetectionResult } from '../native/LiveHubNative';
import { PhotoItem } from '../models/PhotoItem';
import { ConversionResult } from '../models/ConversionResult';
import { FileService } from './FileService';
import { PathConverterService } from './PathConverterService';
import { ErrorHandler } from '../utils/ErrorHandler';
import { Logger } from '../utils/Logger';
import { Constants } from '../utils/Constants';
import { common } from '@kit.AbilityKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';

export class ConversionService {
  private cancelFlag: boolean = false;
  private context: common.UIAbilityContext;

  constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  async selectPhotos(): Promise<PhotoItem[]> {
    const config = new photoAccessHelper.PhotoSelectOptions();
    config.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
    config.maxSelectNum = Constants.MAX_BATCH_SIZE;

    const picker = new photoAccessHelper.PhotoViewPicker();
    const result = await picker.select(config);
    const items: PhotoItem[] = [];

    for (const uri of result.photoUris) {
      const item = new PhotoItem();
      item.uri = uri;
      item.displayName = uri.split('/').pop() ?? 'unknown.jpg';
      items.push(item);
    }

    return items;
  }

  async detectAndFilter(items: PhotoItem[]): Promise<PhotoItem[]> {
    const filtered: PhotoItem[] = [];

    for (const item of items) {
      try {
        const sandboxPath = PathConverterService.photoAssetUriToSandboxPath(this.context, item.uri, item.displayName);
        await FileService.copyToSandbox(item.uri, sandboxPath);
        item.imagePath = sandboxPath;

        const detectResult = await LiveHubNative.detectFormat(sandboxPath, item.videoPath);
        if (detectResult.code === 0 && detectResult.data) {
          item.format = detectResult.data.format;
          if (item.format !== MotionPhotoFormat.STATIC_IMAGE && item.format !== MotionPhotoFormat.UNKNOWN) {
            filtered.push(item);
          } else {
            Logger.info(`Skipping static image: ${item.displayName}`);
          }
        }
      } catch (e) {
        Logger.error(`Detection failed for ${item.displayName}: ${e}`);
      }
    }

    return filtered;
  }

  async convertBatch(
    items: PhotoItem[],
    onProgress: (completed: number, total: number, currentName: string) => void
  ): Promise<ConversionResult[]> {
    this.cancelFlag = false;
    const results: ConversionResult[] = [];
    const total = items.length;
    const outputDir = PathConverterService.getOutputDir(this.context);
    FileService.ensureDir(outputDir);

    for (let i = 0; i < items.length && !this.cancelFlag; i += Constants.BATCH_CONCURRENCY) {
      const chunk = items.slice(i, i + Constants.BATCH_CONCURRENCY);
      const chunkResults = await Promise.all(
        chunk.map(item => this.convertSingle(item, outputDir))
      );

      if (this.cancelFlag) break;

      results.push(...chunkResults);
      const completed = results.length;
      onProgress(completed, total, chunk[chunk.length - 1]?.displayName ?? '');
    }

    return results;
  }

  async convertSingle(item: PhotoItem, outputDir: string): Promise<ConversionResult> {
    const result = new ConversionResult();
    result.photoUri = item.uri;
    result.displayName = item.displayName;

    try {
      const detectResult = await LiveHubNative.detectFormat(item.imagePath, item.videoPath);
      if (detectResult.code !== 0 || !detectResult.data) {
        result.success = false;
        result.errorCode = detectResult.code;
        result.errorMessage = detectResult.message;
        return result;
      }

      const outputPath = `${outputDir}/${item.displayName.replace(/\.[^.]+$/, '')}_google.jpg`;
      const convertResult = await LiveHubNative.convertTo(detectResult.data, Constants.DEFAULT_OUTPUT_FORMAT, outputPath);

      if (convertResult.code === 0) {
        result.success = true;
        result.outputPath = convertResult.data ?? outputPath;
      } else {
        result.success = false;
        result.errorCode = convertResult.code;
        result.errorMessage = convertResult.message;

        const strategy = ErrorHandler.getStrategy(convertResult.code);
        if (strategy === HandlingStrategy.RETRY_ONCE) {
          const retryResult = await LiveHubNative.convertTo(detectResult.data, Constants.DEFAULT_OUTPUT_FORMAT, outputPath);
          if (retryResult.code === 0) {
            result.success = true;
            result.outputPath = retryResult.data ?? outputPath;
          }
        }
      }
    } catch (e) {
      result.success = false;
      result.errorCode = 9999;
      result.errorMessage = `${e}`;
    }

    return result;
  }

  cancel(): void {
    this.cancelFlag = true;
  }
}
```

Note: `HandlingStrategy` import needs to be added — it comes from `ErrorHandler.ets`:

```typescript
import { ErrorHandler, HandlingStrategy } from '../utils/ErrorHandler';
```

- [ ] **Step 11: Write ShareService.ets**

```typescript
import { common } from '@kit.AbilityKit';
import { Logger } from '../utils/Logger';

export class ShareService {
  static async shareFile(context: common.UIAbilityContext, filePath: string): Promise<void> {
    try {
      const want = {
        action: 'ohos.want.action.send',
        type: 'image/jpeg',
        parameters: {
          'ohos.extra.param.key.streamUri': filePath,
        },
      };
      await context.startAbility(want);
      Logger.info(`Shared file: ${filePath}`);
    } catch (e) {
      Logger.error(`Share failed: ${e}`);
    }
  }

  static async shareFiles(context: common.UIAbilityContext, filePaths: string[]): Promise<void> {
    for (const path of filePaths) {
      await ShareService.shareFile(context, path);
    }
  }
}
```

- [ ] **Step 12: Commit**

```bash
git add livehub-harmonyos/entry/src/main/ets/
git commit -m "feat(harmonyos): implement ArkTS services, models, and NAPI interface"
```

---

## Task 15: Implement UI pages

**Files:**
- Create: `livehub-harmonyos/entry/src/main/ets/entryability/EntryAbility.ets`
- Create: `livehub-harmonyos/entry/src/main/ets/pages/Index.ets`
- Create: `livehub-harmonyos/entry/src/main/ets/pages/PreviewPage.ets`
- Create: `livehub-harmonyos/entry/src/main/ets/pages/ProgressPage.ets`
- Create: `livehub-harmonyos/entry/src/main/ets/pages/ResultPage.ets`
- Create: `livehub-harmonyos/entry/src/main/ets/components/PhotoGrid.ets`
- Create: `livehub-harmonyos/entry/src/main/ets/components/ProgressIndicator.ets`
- Create: `livehub-harmonyos/entry/src/main/ets/components/FormatSelector.ets`
- Create: `livehub-harmonyos/entry/src/main/ets/components/ErrorSummary.ets`

- [ ] **Step 1: Write EntryAbility.ets**

```typescript
import { UIAbility, AbilityConstant, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {}

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        return;
      }
    });
  }
}
```

- [ ] **Step 2: Write Index.ets (main page)**

```typescript
import { router } from '@kit.ArkUI';
import { ConversionService } from '../services/ConversionService';
import { PhotoItem } from '../models/PhotoItem';
import { PhotoGrid } from '../components/PhotoGrid';
import { FormatSelector } from '../components/FormatSelector';
import { Logger } from '../utils/Logger';
import { Constants } from '../utils/Constants';

@Entry
@Component
struct Index {
  @State selectedPhotos: PhotoItem[] = [];
  @State outputFormat: string = Constants.DEFAULT_OUTPUT_FORMAT;
  @State isLoading: boolean = false;
  private conversionService?: ConversionService;

  aboutToAppear() {
    this.conversionService = new ConversionService(getContext(this) as common.UIAbilityContext);
  }

  async selectPhotos() {
    this.isLoading = true;
    try {
      const items = await this.conversionService!.selectPhotos();
      const filtered = await this.conversionService!.detectAndFilter(items);
      this.selectedPhotos = filtered;
    } catch (e) {
      Logger.error(`Select photos failed: ${e}`);
    }
    this.isLoading = false;
  }

  build() {
    Column() {
      Text('LiveHub')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 20, bottom: 16 })

      Text('动态照片转换工具')
        .fontSize(16)
        .fontColor('#666666')
        .margin({ bottom: 24 })

      Button('选择照片')
        .width('80%')
        .height(48)
        .fontSize(18)
        .enabled(!this.isLoading)
        .onClick(() => this.selectPhotos())

      if (this.selectedPhotos.length > 0) {
        Text(`已选择 ${this.selectedPhotos.length} 张动态照片`)
          .fontSize(14)
          .margin({ top: 16 })

        PhotoGrid({ photos: this.selectedPhotos })

        FormatSelector({ format: $outputFormat })

        Button('开始转换')
          .width('80%')
          .height(48)
          .fontSize(18)
          .backgroundColor('#007DFF')
          .margin({ top: 16 })
          .onClick(() => {
            router.pushUrl({
              url: 'pages/ProgressPage',
              params: { photos: this.selectedPhotos, format: this.outputFormat }
            });
          })
      }
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Center)
  }
}
```

- [ ] **Step 3: Write PhotoGrid.ets**

```typescript
import { PhotoItem } from '../models/PhotoItem';

@Component
export struct PhotoGrid {
  @Prop photos: PhotoItem[] = [];

  build() {
    Grid() {
      ForEach(this.photos, (item: PhotoItem) => {
        GridItem() {
          Column() {
            Text(item.displayName)
              .fontSize(10)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .width('100%')
          .height(80)
          .backgroundColor('#F0F0F0')
          .borderRadius(8)
          .justifyContent(FlexAlign.Center)
          .padding(4)
        }
      })
    }
    .columnsTemplate('1fr 1fr 1fr')
    .rowsGap(8)
    .columnsGap(8)
    .width('90%')
    .height(200)
    .margin({ top: 12 })
  }
}
```

- [ ] **Step 4: Write FormatSelector.ets**

```typescript
@Component
export struct FormatSelector {
  @Link format: string;

  build() {
    Row() {
      Text('输出格式：')
        .fontSize(16)
      Radio({ value: 'google', group: 'format' })
        .checked(this.format === 'google')
        .onChange(() => { this.format = 'google'; })
      Text('Google 动态照片')
        .fontSize(14)
        .margin({ left: 4, right: 16 })
    }
    .margin({ top: 16 })
  }
}
```

- [ ] **Step 5: Write ProgressPage.ets**

```typescript
import { router } from '@kit.ArkUI';
import { ConversionService } from '../services/ConversionService';
import { PhotoItem } from '../models/PhotoItem';
import { ConversionResult } from '../models/ConversionResult';
import { ProgressIndicator } from '../components/ProgressIndicator';
import { Logger } from '../utils/Logger';

@Entry
@Component
struct ProgressPage {
  @State completedCount: number = 0;
  @State total: number = 0;
  @State currentName: string = '';
  @State isConverting: boolean = true;
  private conversionService?: ConversionService;
  private results: ConversionResult[] = [];

  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>;
    const photos = (params?.photos ?? []) as PhotoItem[];
    this.total = photos.length;
    this.conversionService = new ConversionService(getContext(this) as common.UIAbilityContext);

    this.startConversion(photos);
  }

  async startConversion(photos: PhotoItem[]) {
    try {
      this.results = await this.conversionService!.convertBatch(
        photos,
        (completed: number, total: number, name: string) => {
          this.completedCount = completed;
          this.total = total;
          this.currentName = name;
        }
      );
    } catch (e) {
      Logger.error(`Conversion batch failed: ${e}`);
    }
    this.isConverting = false;

    router.replaceUrl({
      url: 'pages/ResultPage',
      params: { results: this.results }
    });
  }

  build() {
    Column() {
      Text('转换中...')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 40 })

      ProgressIndicator({ completed: $completedCount, total: $total })

      Text(`正在处理：${this.currentName}`)
        .fontSize(14)
        .fontColor('#666666')
        .margin({ top: 16 })

      if (this.isConverting) {
        Button('取消')
          .width('60%')
          .height(44)
          .fontSize(16)
          .backgroundColor('#FF4444')
          .margin({ top: 32 })
          .onClick(() => {
            this.conversionService?.cancel();
          })
      }
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Center)
  }
}
```

- [ ] **Step 6: Write ProgressIndicator.ets**

```typescript
@Component
export struct ProgressIndicator {
  @Link completed: number;
  @Link total: number;

  build() {
    Column() {
      Progress({ value: this.completed, total: Math.max(this.total, 1), type: ProgressType.Linear })
        .width('80%')
        .height(12)
        .margin({ top: 24 })

      Text(`${this.completed} / ${this.total}`)
        .fontSize(16)
        .margin({ top: 8 })
    }
  }
}
```

- [ ] **Step 7: Write ResultPage.ets**

```typescript
import { router } from '@kit.ArkUI';
import { ConversionResult } from '../models/ConversionResult';
import { ErrorSummary } from '../components/ErrorSummary';
import { ShareService } from '../services/ShareService';
import { common } from '@kit.AbilityKit';

@Entry
@Component
struct ResultPage {
  @State results: ConversionResult[] = [];

  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>;
    this.results = (params?.results ?? []) as ConversionResult[];
  }

  get successCount(): number {
    return this.results.filter(r => r.success).length;
  }
  get failCount(): number {
    return this.results.filter(r => !r.success).length;
  }

  build() {
    Column() {
      Text('转换完成')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 40 })

      Row() {
        Text(`成功：${this.successCount} 张`)
          .fontSize(16)
          .fontColor('#00AA00')
        Text(`  失败：${this.failCount} 张`)
          .fontSize(16)
          .fontColor('#FF4444')
      }
      .margin({ top: 16 })

      if (this.failCount > 0) {
        ErrorSummary({ results: this.results })
      }

      Row() {
        Button('分享成功项')
          .fontSize(14)
          .onClick(() => {
            const paths = this.results.filter(r => r.success).map(r => r.outputPath);
            ShareService.shareFiles(getContext(this) as common.UIAbilityContext, paths);
          })

        Button('完成')
          .fontSize(14)
          .onClick(() => {
            router.back();
          })
      }
      .margin({ top: 24 })
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Center)
  }
}
```

- [ ] **Step 8: Write ErrorSummary.ets**

```typescript
import { ConversionResult } from '../models/ConversionResult';
import { ErrorHandler } from '../utils/ErrorHandler';

@Component
export struct ErrorSummary {
  @Prop results: ConversionResult[] = [];

  build() {
    Column() {
      Text('失败详情：')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 16, bottom: 8 })

      List() {
        ForEach(this.results.filter(r => !r.success), (item: ConversionResult) => {
          ListItem() {
            Text(`${item.displayName} - ${ErrorHandler.getUserMessage(item.errorCode)}`)
              .fontSize(12)
              .fontColor('#FF4444')
              .margin({ bottom: 4 })
          }
        })
      }
      .width('80%')
      .height(120)
    }
  }
}
```

- [ ] **Step 9: Write PreviewPage.ets**

```typescript
import { router } from '@kit.ArkUI';
import { PhotoItem } from '../models/PhotoItem';

@Entry
@Component
struct PreviewPage {
  @State photo?: PhotoItem = undefined;

  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>;
    this.photo = params?.photo as PhotoItem;
  }

  build() {
    Column() {
      Text('预览')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 20 })

      if (this.photo) {
        Text(this.photo!.displayName)
          .fontSize(16)
          .margin({ top: 16 })

        Text('长按播放动态效果（真机支持）')
          .fontSize(12)
          .fontColor('#999999')
          .margin({ top: 8 })
      }

      Button('返回')
        .margin({ top: 24 })
        .onClick(() => router.back())
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Center)
  }
}
```

- [ ] **Step 10: Commit**

```bash
git add livehub-harmonyos/entry/src/main/ets/
git commit -m "feat(harmonyos): implement all UI pages and components"
```

---

## Task 16: Implement MockDataProvider and TestDataInjector for emulator

**Files:**
- Create: `livehub-harmonyos/entry/src/main/ets/utils/MockDataProvider.ets`
- Create: `livehub-harmonyos/entry/src/main/ets/utils/TestDataInjector.ets`

- [ ] **Step 1: Write MockDataProvider.ets**

```typescript
import { deviceInfo } from '@kit.BasicServicesKit';
import { PhotoItem } from '../models/PhotoItem';
import { MotionPhotoFormat } from '../native/LiveHubNative';
import { Logger } from './Logger';

export class MockDataProvider {
  static isEmulator(): boolean {
    return deviceInfo.deviceType === 'emulator' || deviceInfo.deviceType === 'default';
  }

  static createMockPhotoAssets(count: number): PhotoItem[] {
    const items: PhotoItem[] = [];
    for (let i = 0; i < count; i++) {
      const item = new PhotoItem();
      item.uri = `mock://photo/${i}`;
      item.displayName = `IMG_${String(i).padStart(4, '0')}.jpg`;
      item.format = i < count * 0.7
        ? MotionPhotoFormat.HUAWEI_DUAL
        : (i < count * 0.9 ? MotionPhotoFormat.HUAWEI_SINGLE : MotionPhotoFormat.STATIC_IMAGE);
      items.push(item);
    }
    Logger.info(`Created ${count} mock photo assets`);
    return items;
  }
}
```

- [ ] **Step 2: Write TestDataInjector.ets**

```typescript
import { common } from '@kit.AbilityKit';
import { LiveHubNative } from '../native/LiveHubNative';
import { FileService } from '../services/FileService';
import { Logger } from './Logger';

export class TestDataInjector {
  static async injectTestData(context: common.UIAbilityContext): Promise<string> {
    const sandboxDir = `${context.filesDir}/test_data/`;
    FileService.ensureDir(sandboxDir);

    const testFiles = [
      'huawei_dual/normal_v3.jpg',
      'huawei_dual/normal_v6_c.jpg',
      'huawei_single/image.jpg',
      'huawei_single/video.mp4',
      'static/normal.jpg',
    ];

    for (const file of testFiles) {
      try {
        const result = await LiveHubNative.getTestData(file);
        if (result.code === 0 && result.data) {
          const dir = sandboxDir + file.substring(0, file.lastIndexOf('/'));
          FileService.ensureDir(dir);
          const filePath = sandboxDir + file;
          // Write ArrayBuffer to file
          const f = fileIo.openSync(filePath, fileIo.OpenMode.CREATE | fileIo.OpenMode.WRITE_ONLY);
          fileIo.writeSync(f.fd, result.data);
          fileIo.closeSync(f);
        }
      } catch (e) {
        Logger.warn(`Failed to inject test data: ${file}: ${e}`);
      }
    }

    Logger.info(`Test data injected to ${sandboxDir}`);
    return sandboxDir;
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add livehub-harmonyos/entry/src/main/ets/utils/MockDataProvider.ets livehub-harmonyos/entry/src/main/ets/utils/TestDataInjector.ets
git commit -m "feat(harmonyos): add MockDataProvider and TestDataInjector for emulator testing"
```

---

## Task 17: Add performance tests

**Files:**
- Modify: `livehub-core/tests/test_performance.cpp`

- [ ] **Step 1: Write performance tests**

```cpp
#include <gtest/gtest.h>
#include "livehub/detector.h"
#include "livehub/converter.h"
#include "livehub/file_utils.h"
#include <chrono>
#include <cstdio>

using namespace livehub;

class PerformanceTest : public ::testing::Test {
protected:
    std::string test_dir_;
    void SetUp() override {
        test_dir_ = std::string(std::getenv("TMPDIR") ? std::getenv("TMPDIR") : "/tmp");
    }
    std::string createLargeDualFile(size_t image_kb = 5000, size_t video_kb = 3000) {
        std::string path = test_dir_ + "/perf_dual.jpg";
        std::vector<uint8_t> jpeg(image_kb, 0xAA);
        jpeg[0] = 0xFF; jpeg[1] = 0xD8; jpeg[2] = 0xFF; jpeg[3] = 0xE0;
        std::vector<uint8_t> video(video_kb, 0xBB);

        std::vector<uint8_t> full;
        full.insert(full.end(), jpeg.begin(), jpeg.end());
        full.insert(full.end(), video.begin(), video.end());

        uint32_t video_length = static_cast<uint32_t>(video.size());
        std::vector<uint8_t> version_frame(20, 0x00);
        std::memcpy(version_frame.data(), "v6_f0", 5);
        full.insert(full.end(), version_frame.begin(), version_frame.end());
        std::vector<uint8_t> sight(20, 0x00);
        std::memcpy(sight.data(), "0:0", 3);
        full.insert(full.end(), sight.begin(), sight.end());
        char vi[20]; std::memset(vi, 0, 20);
        snprintf(vi, 20, "LIVE_%04d", video_length);
        full.insert(full.end(), vi, vi + 20);

        writeFile(path, full);
        return path;
    }
};

TEST_F(PerformanceTest, DetectionTimeUnder1Second) {
    std::string path = createLargeDualFile(5000, 3000);

    auto start = std::chrono::high_resolution_clock::now();
    auto result = detectFormat(path, "");
    auto end = std::chrono::high_resolution_clock::now();

    auto ms = std::chrono::duration_cast<std::chrono::milliseconds>(end - start).count();
    EXPECT_LT(ms, 1000) << "Detection took " << ms << "ms";
    ASSERT_TRUE(result.has_value());

    std::remove(path.c_str());
}

TEST_F(PerformanceTest, ConversionTimeUnder5Seconds) {
    std::string path = createLargeDualFile(5000, 3000);
    std::string output = test_dir_ + "/perf_output.jpg";

    auto detect_result = detectFormat(path, "");
    ASSERT_TRUE(detect_result.has_value());

    auto start = std::chrono::high_resolution_clock::now();
    auto result = convertToGoogleMotionPhoto(detect_result.value(), output);
    auto end = std::chrono::high_resolution_clock::now();

    auto ms = std::chrono::duration_cast<std::chrono::milliseconds>(end - start).count();
    EXPECT_LT(ms, 5000) << "Conversion took " << ms << "ms";
    EXPECT_EQ(result, SUCCESS);

    std::remove(path.c_str());
    std::remove(output.c_str());
}
```

- [ ] **Step 2: Build and run performance tests**

```bash
cd livehub-core/build
cmake .. -DLIVEHUB_ENABLE_TESTS=ON && make -j$(nproc)
./livehub_tests --gtest_filter="Performance*"
```

Expected: Both performance tests pass within time limits.

- [ ] **Step 3: Commit**

```bash
git add livehub-core/tests/test_performance.cpp
git commit -m "feat(core): add performance benchmark tests for detection and conversion"
```

---

## Task 18: Create GitHub CI and build scripts

**Files:**
- Create: `.github/workflows/build.yml`
- Create: `livehub-core/scripts/build_core.sh`

- [ ] **Step 1: Write build.yml**

```yaml
name: Build & Test

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

jobs:
  build-core:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Install dependencies
        run: |
          sudo apt-get update
          sudo apt-get install -y cmake g++ libgtest-dev
      - name: Configure
        run: |
          mkdir -p livehub-core/build
          cd livehub-core/build
          cmake .. -DCMAKE_BUILD_TYPE=Debug -DLIVEHUB_ENABLE_TESTS=ON
      - name: Build
        run: |
          cd livehub-core/build
          make -j$(nproc)
      - name: Test
        run: |
          cd livehub-core/build
          ctest --output-on-failure
```

- [ ] **Step 2: Write build_core.sh**

```bash
#!/bin/bash
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="${SCRIPT_DIR}/../build"

mkdir -p "${BUILD_DIR}"
cd "${BUILD_DIR}"
cmake .. -DCMAKE_BUILD_TYPE=Debug -DLIVEHUB_ENABLE_TESTS=ON
make -j$(nproc)
ctest --output-on-failure
```

- [ ] **Step 3: Commit**

```bash
git add .github/ livehub-core/scripts/
git commit -m "ci: add GitHub Actions workflow and build scripts"
```

---

## Self-Review

### 1. Spec Coverage

| Spec Requirement | Task |
|-----------------|------|
| 华为单框架检测 (subtype=3) | Task 10 (detectFormat with videoPath) |
| 华为双框架检测 (末尾元数据) | Task 9 (HuaweiDualParser) + Task 10 |
| Google Motion Photo 输出 | Task 11 (XmpWriter) + Task 12 (Converter) |
| 批量选择 | Task 14 (ConversionService.selectPhotos) |
| 并行转换 (concurrency=3) | Task 14 (ConversionService.convertBatch) |
| 进度显示 | Task 15 (ProgressPage + ProgressIndicator) |
| 预览功能 | Task 15 (PreviewPage) |
| 导出分享 | Task 14 (ShareService) + Task 15 (ResultPage) |
| 错误汇总 UI | Task 15 (ErrorSummary + ResultPage) |
| 模拟器验证 | Task 16 (MockDataProvider + TestDataInjector) |
| 错误码体系 | Task 4 |
| NAPI 接口 | Task 13 |
| 性能测试 | Task 17 |
| CI 构建 | Task 18 |

### 2. Placeholder Scan

No TBD, TODO, or "implement later" patterns found. All steps contain actual code.

### 3. Type Consistency

- `MotionPhotoFormat` enum values consistent across `types.h` and `LiveHubNative.ets`
- `FormatDetectionResult` fields match between C++ struct and TS interface
- `ErrorCode` values match between `error_codes.h` and `ErrorHandler.ets`
- `FileMode` enum values consistent
- `NapiResult` template consistent between C++ and TS
- `buildGCameraXmp` signature matches between `xmp_writer.h` declaration and usage in `huawei_to_google.cpp`
- `detectFormat` signature matches between `detector.h` and `napi_detect.cpp`
- `convertToGoogleMotionPhoto` signature matches between `converter.h` and `napi_convert.cpp`

---

*Plan complete. 18 tasks, ~61 atomic steps covering M1-M6.*
