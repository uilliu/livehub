#pragma once

#include "livehub/types.h"
#include "livehub/file_utils.h"
#include <string>

namespace livehub {

Result<FormatDetectionResult> detectFormat(const std::string& imagePath, const std::string& videoPath);

}  // namespace livehub
