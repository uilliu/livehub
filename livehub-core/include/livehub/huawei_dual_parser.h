#pragma once

#include "livehub/types.h"
#include "livehub/file_utils.h"
#include <string>

namespace livehub {

Result<HuaweiDualMetadata> parseHuaweiDualMetadata(const std::string& filePath);
bool isHuaweiDualFormat(const std::string& filePath);

}  // namespace livehub
