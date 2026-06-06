#include "livehub/huawei_dual_parser.h"
#include "livehub/error_codes.h"
#include <cstring>
#include <cstdlib>

namespace livehub {

Result<HuaweiDualMetadata> parseHuaweiDualMetadata(const std::string& filePath) {
    auto size_result = getFileSize(filePath);
    if (!size_result.has_value()) {
        return Result<HuaweiDualMetadata>::Err(size_result.err().code(), filePath);
    }
    int64_t file_size = size_result.value();

    if (file_size < 60) {
        return Result<HuaweiDualMetadata>::Err(ERR_TAIL_METADATA_INVALID, "file too small");
    }

    auto tail = readFileRange(filePath, file_size - 60, 60);
    if (!tail.has_value()) {
        return Result<HuaweiDualMetadata>::Err(tail.err().code(), filePath);
    }
    const auto& data = tail.value();

    std::string video_info(data.data() + 40, data.data() + 60);
    if (video_info.substr(0, 5) != "LIVE_") {
        return Result<HuaweiDualMetadata>::Err(ERR_NOT_MOTION_PHOTO, "no LIVE_ prefix");
    }

    HuaweiDualMetadata meta;
    std::string length_str = video_info.substr(5);
    meta.video_length = static_cast<uint32_t>(std::atoi(length_str.c_str()));

    std::string sight_str(data.data() + 20, data.data() + 40);
    size_t colon_pos = sight_str.find(':');
    if (colon_pos != std::string::npos) {
        meta.sight_start_ms = static_cast<uint16_t>(std::atoi(sight_str.substr(0, colon_pos).c_str()));
        meta.sight_end_ms = static_cast<uint16_t>(std::atoi(sight_str.substr(colon_pos + 1).c_str()));
    }

    std::string version_frame(data.data(), data.data() + 20);
    meta.version_string = std::string(version_frame.c_str());

    if (version_frame.substr(0, 1) == "v") {
        size_t underscore = version_frame.find('_');
        if (underscore != std::string::npos) {
            meta.version = static_cast<uint8_t>(std::atoi(version_frame.substr(1, underscore - 1).c_str()));
            size_t f_pos = version_frame.find('f', underscore);
            if (f_pos != std::string::npos) {
                meta.cover_frame_num = static_cast<uint16_t>(std::atoi(version_frame.substr(f_pos + 1).c_str()));
            }
        }
    }

    meta.has_cinemagraph = (version_frame.find("_c") != std::string::npos);

    if (meta.has_cinemagraph && file_size >= 64) {
        auto cinema_len_data = readFileRange(filePath, file_size - 64, 4);
        if (cinema_len_data.has_value() && cinema_len_data.value().size() >= 4) {
            const auto& cl = cinema_len_data.value();
            meta.cinema_length = (static_cast<uint32_t>(cl[0]) << 24) |
                                 (static_cast<uint32_t>(cl[1]) << 16) |
                                 (static_cast<uint32_t>(cl[2]) << 8) |
                                 static_cast<uint32_t>(cl[3]);
        }
    }

    return Result<HuaweiDualMetadata>::Ok(meta);
}

bool isHuaweiDualFormat(const std::string& filePath) {
    auto result = parseHuaweiDualMetadata(filePath);
    return result.has_value();
}

}  // namespace livehub
