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
