#include "livehub/detector.h"
#include "livehub/huawei_dual_parser.h"

namespace livehub {

Result<FormatDetectionResult> detectHuaweiDual(const std::string& imagePath) {
    auto meta_result = parseHuaweiDualMetadata(imagePath);
    if (!meta_result.has_value()) {
        return Result<FormatDetectionResult>::Err(meta_result.err().code(), imagePath);
    }

    auto file_size = getFileSize(imagePath);
    if (!file_size.has_value()) {
        return Result<FormatDetectionResult>::Err(file_size.err().code(), imagePath);
    }

    FormatDetectionResult result;
    result.format = MotionPhotoFormat::HUAWEI_DUAL;
    result.file_mode = FileMode::EMBEDDED;
    result.image_path = imagePath;

    auto& meta = meta_result.value();
    int64_t fs = file_size.value();
    int64_t cinema_extra = meta.has_cinemagraph ? (meta.cinema_length + 4) : 0;

    result.video_offset = fs - meta.video_length - 40;
    result.video_length = fs - 60 - cinema_extra - result.video_offset;
    result.metadata = meta;

    return Result<FormatDetectionResult>::Ok(result);
}

}  // namespace livehub
