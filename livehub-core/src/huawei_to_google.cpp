#include "livehub/converter.h"
#include "livehub/xmp_writer.h"
#include "livehub/file_utils.h"
#include "livehub/huawei_dual_parser.h"

namespace livehub {

static ErrorCode convertHuaweiSingleToGoogle(const FormatDetectionResult& detection,
                                              const std::string& outputPath) {
    auto image_data = readFile(detection.image_path);
    if (!image_data.has_value()) return image_data.err().code();

    auto video_data = readFile(detection.video_path);
    if (!video_data.has_value()) return video_data.err().code();

    std::vector<uint8_t> merged;
    merged.insert(merged.end(), image_data.value().begin(), image_data.value().end());
    merged.insert(merged.end(), video_data.value().begin(), video_data.value().end());

    ErrorCode write_result = writeFile(outputPath, merged);
    if (write_result != SUCCESS) return write_result;

    int32_t video_offset = static_cast<int32_t>(image_data.value().size());
    return insertXmpIntoJpeg(outputPath, buildGCameraXmp(video_offset));
}

static ErrorCode convertHuaweiDualToGoogle(const FormatDetectionResult& detection,
                                            const std::string& outputPath) {
    auto file_size = getFileSize(detection.image_path);
    if (!file_size.has_value()) return file_size.err().code();

    int64_t fs = file_size.value();
    const auto& meta = detection.metadata;
    int64_t cinema_extra = meta.has_cinemagraph ? (meta.cinema_length + 4) : 0;

    int64_t video_start = fs - meta.video_length - 40;
    int64_t video_end = fs - 60 - cinema_extra;
    int64_t image_end = video_start;

    if (video_start < 0 || video_end <= video_start || image_end <= 0) {
        return ERR_CONVERT_FAILED;
    }

    auto image_data = readFileRange(detection.image_path, 0, image_end);
    if (!image_data.has_value()) return image_data.err().code();

    auto video_data = readFileRange(detection.image_path, video_start, video_end - video_start);
    if (!video_data.has_value()) return video_data.err().code();

    std::vector<uint8_t> merged;
    merged.insert(merged.end(), image_data.value().begin(), image_data.value().end());
    merged.insert(merged.end(), video_data.value().begin(), video_data.value().end());

    ErrorCode write_result = writeFile(outputPath, merged);
    if (write_result != SUCCESS) return write_result;

    int32_t video_offset = static_cast<int32_t>(image_data.value().size());
    return insertXmpIntoJpeg(outputPath, buildGCameraXmp(video_offset));
}

ErrorCode convertToGoogleMotionPhoto(const FormatDetectionResult& detection,
                                     const std::string& outputPath) {
    if (outputPath.empty()) {
        return ERR_OUTPUT_PATH_INVALID;
    }

    switch (detection.format) {
        case MotionPhotoFormat::HUAWEI_SINGLE:
            return convertHuaweiSingleToGoogle(detection, outputPath);
        case MotionPhotoFormat::HUAWEI_DUAL:
            return convertHuaweiDualToGoogle(detection, outputPath);
        default:
            return ERR_NOT_MOTION_PHOTO;
    }
}

}  // namespace livehub
