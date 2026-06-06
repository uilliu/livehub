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
