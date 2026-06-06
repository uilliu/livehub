#pragma once

#include "livehub/types.h"
#include "livehub/error_codes.h"
#include <string>

namespace livehub {

ErrorCode convertToGoogleMotionPhoto(const FormatDetectionResult& detection, const std::string& outputPath);

}  // namespace livehub
