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
