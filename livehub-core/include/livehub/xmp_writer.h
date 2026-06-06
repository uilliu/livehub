#pragma once

#include "livehub/error_codes.h"
#include <cstdint>
#include <string>

namespace livehub {

std::string buildGCameraXmp(int32_t videoOffset);
ErrorCode insertXmpIntoJpeg(const std::string& jpegPath, const std::string& xmpXml);

}  // namespace livehub
