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
