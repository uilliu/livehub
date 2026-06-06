#include "livehub/detector.h"
#include "livehub/huawei_dual_parser.h"

namespace livehub {

FormatDetectionResult detectHuaweiSingle(const std::string& imagePath, const std::string& videoPath);
Result<FormatDetectionResult> detectHuaweiDual(const std::string& imagePath);

Result<FormatDetectionResult> detectFormat(const std::string& imagePath, const std::string& videoPath) {
    if (imagePath.empty()) {
        return Result<FormatDetectionResult>::Err(ERR_INVALID_PARAMETER, "imagePath is empty");
    }

    auto size = getFileSize(imagePath);
    if (!size.has_value()) {
        return Result<FormatDetectionResult>::Err(size.err().code(), imagePath);
    }

    if (!videoPath.empty()) {
        auto vid_size = getFileSize(videoPath);
        if (!vid_size.has_value()) {
            return Result<FormatDetectionResult>::Err(vid_size.err().code(), videoPath);
        }
        return Result<FormatDetectionResult>::Ok(detectHuaweiSingle(imagePath, videoPath));
    }

    if (isHuaweiDualFormat(imagePath)) {
        return detectHuaweiDual(imagePath);
    }

    FormatDetectionResult result;
    result.format = MotionPhotoFormat::STATIC_IMAGE;
    result.file_mode = FileMode::SEPARATE;
    result.image_path = imagePath;
    return Result<FormatDetectionResult>::Ok(result);
}

}  // namespace livehub
