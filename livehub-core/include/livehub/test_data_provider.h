#pragma once

#include "livehub/types.h"
#include "livehub/file_utils.h"
#include <string>
#include <vector>

namespace livehub {

struct TestFileSet {
    std::string image_path;
    std::string video_path;
    std::string dual_path;
};

Result<TestFileSet> generateHuaweiSingleTestData(const std::string& output_dir);
Result<std::string> generateHuaweiDualTestData(const std::string& output_dir, uint32_t video_size = 5000);
Result<std::string> generateStaticImageTestData(const std::string& output_dir);
Result<std::string> generateGoogleMotionPhotoTestData(const std::string& output_dir);

}
