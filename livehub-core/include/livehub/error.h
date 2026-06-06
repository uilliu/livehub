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
