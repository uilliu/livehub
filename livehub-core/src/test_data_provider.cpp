#include "livehub/test_data_provider.h"
#include "livehub/xmp_writer.h"
#include "livehub/error_codes.h"
#include <cstring>
#include <iomanip>
#include <sstream>

namespace livehub {

static std::vector<uint8_t> makeMinimalJpeg() {
    std::vector<uint8_t> jpeg;
    jpeg.insert(jpeg.end(), {0xFF, 0xD8});
    jpeg.insert(jpeg.end(), {0xFF, 0xE0});
    uint16_t app0_len = 16;
    jpeg.push_back(static_cast<uint8_t>((app0_len >> 8) & 0xFF));
    jpeg.push_back(static_cast<uint8_t>(app0_len & 0xFF));
    const char* id = "JFIF\x00";
    for (int i = 0; i < 5; ++i) jpeg.push_back(static_cast<uint8_t>(id[i]));
    jpeg.insert(jpeg.end(), 10, 0x00);
    std::vector<uint8_t> padding(256, 0xAB);
    jpeg.insert(jpeg.end(), padding.begin(), padding.end());
    jpeg.insert(jpeg.end(), {0xFF, 0xD9});
    return jpeg;
}

static std::vector<uint8_t> makeMinimalMp4(uint32_t size) {
    uint32_t box_size = size < 12 ? 12 : size;
    std::vector<uint8_t> mp4(box_size, 0x00);
    mp4[0] = static_cast<uint8_t>((box_size >> 24) & 0xFF);
    mp4[1] = static_cast<uint8_t>((box_size >> 16) & 0xFF);
    mp4[2] = static_cast<uint8_t>((box_size >> 8) & 0xFF);
    mp4[3] = static_cast<uint8_t>(box_size & 0xFF);
    mp4[4] = 'f'; mp4[5] = 't'; mp4[6] = 'y'; mp4[7] = 'p';
    mp4[8] = 'i'; mp4[9] = 's'; mp4[10] = 'o'; mp4[11] = 'm';
    return mp4;
}

static std::string ensureTrailingSlash(const std::string& dir) {
    if (dir.empty()) return "./";
    if (dir.back() == '/' || dir.back() == '\\') return dir;
    return dir + "/";
}

Result<TestFileSet> generateHuaweiSingleTestData(const std::string& output_dir) {
    std::string dir = ensureTrailingSlash(output_dir);
    std::string image_path = dir + "huawei_single.jpg";
    std::string video_path = dir + "huawei_single.mp4";

    auto jpeg = makeMinimalJpeg();
    auto ec = writeFile(image_path, jpeg);
    if (ec != SUCCESS) {
        return Result<TestFileSet>::Err(ec, "failed to write huawei single jpeg");
    }

    auto mp4 = makeMinimalMp4(12);
    ec = writeFile(video_path, mp4);
    if (ec != SUCCESS) {
        return Result<TestFileSet>::Err(ec, "failed to write huawei single mp4");
    }

    TestFileSet set;
    set.image_path = image_path;
    set.video_path = video_path;
    return Result<TestFileSet>::Ok(set);
}

Result<std::string> generateHuaweiDualTestData(const std::string& output_dir, uint32_t video_size) {
    std::string dir = ensureTrailingSlash(output_dir);
    std::string dual_path = dir + "huawei_dual.jpg";

    auto jpeg = makeMinimalJpeg();
    auto video = makeMinimalMp4(video_size);

    std::string version_field = "v1_0f1           ";
    version_field.resize(20, ' ');

    std::string sight_field = "0:3000            ";
    sight_field.resize(20, ' ');

    std::ostringstream live_oss;
    live_oss << "LIVE_" << std::setw(9) << std::setfill('0') << video.size();
    std::string live_field = live_oss.str();
    live_field.resize(20, ' ');

    std::vector<uint8_t> file_data;
    file_data.insert(file_data.end(), jpeg.begin(), jpeg.end());
    file_data.insert(file_data.end(), video.begin(), video.end());
    file_data.insert(file_data.end(), version_field.begin(), version_field.end());
    file_data.insert(file_data.end(), sight_field.begin(), sight_field.end());
    file_data.insert(file_data.end(), live_field.begin(), live_field.end());

    auto ec = writeFile(dual_path, file_data);
    if (ec != SUCCESS) {
        return Result<std::string>::Err(ec, "failed to write huawei dual file");
    }

    return Result<std::string>::Ok(dual_path);
}

Result<std::string> generateStaticImageTestData(const std::string& output_dir) {
    std::string dir = ensureTrailingSlash(output_dir);
    std::string image_path = dir + "static_image.jpg";

    auto jpeg = makeMinimalJpeg();
    auto ec = writeFile(image_path, jpeg);
    if (ec != SUCCESS) {
        return Result<std::string>::Err(ec, "failed to write static image");
    }

    return Result<std::string>::Ok(image_path);
}

Result<std::string> generateGoogleMotionPhotoTestData(const std::string& output_dir) {
    std::string dir = ensureTrailingSlash(output_dir);
    std::string image_path = dir + "google_motion.jpg";

    auto jpeg = makeMinimalJpeg();
    auto video = makeMinimalMp4(12);

    auto ec = writeFile(image_path, jpeg);
    if (ec != SUCCESS) {
        return Result<std::string>::Err(ec, "failed to write google motion jpeg");
    }

    ec = appendFile(image_path, video);
    if (ec != SUCCESS) {
        return Result<std::string>::Err(ec, "failed to append video to google motion file");
    }

    std::string xmp = buildGCameraXmp(static_cast<int32_t>(jpeg.size()));
    ec = insertXmpIntoJpeg(image_path, xmp);
    if (ec != SUCCESS) {
        return Result<std::string>::Err(ec, "failed to insert xmp into google motion jpeg");
    }

    return Result<std::string>::Ok(image_path);
}

}
