#include <gtest/gtest.h>
#include "livehub/detector.h"
#include "livehub/file_utils.h"
#include <cstring>
#include <cstdio>

using namespace livehub;

class DetectorTest : public ::testing::Test {
protected:
    std::string test_dir_;
    void SetUp() override {
        test_dir_ = std::string(std::getenv("TMPDIR") ? std::getenv("TMPDIR") : "/tmp");
    }
    void TearDown() override {}
    std::string createStaticJpeg() {
        std::string path = test_dir_ + "/static.jpg";
        std::vector<uint8_t> data = {0xFF, 0xD8, 0xFF, 0xE0};
        for (int i = 0; i < 100; i++) data.push_back(0x00);
        writeFile(path, data);
        return path;
    }
    std::string createHuaweiDualFile() {
        std::string path = test_dir_ + "/huawei_dual.jpg";
        std::vector<uint8_t> jpeg = {0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x02, 0x00, 0x00};
        std::vector<uint8_t> video(5000, 0x00);
        std::vector<uint8_t> full;
        full.insert(full.end(), jpeg.begin(), jpeg.end());
        full.insert(full.end(), video.begin(), video.end());
        std::vector<uint8_t> version_frame(20, 0x00);
        std::memcpy(version_frame.data(), "v3_f31", 6);
        full.insert(full.end(), version_frame.begin(), version_frame.end());
        std::vector<uint8_t> sight(20, 0x00);
        std::memcpy(sight.data(), "0:0", 3);
        full.insert(full.end(), sight.begin(), sight.end());
        char vi[20]; std::memset(vi, 0, 20);
        snprintf(vi, 20, "LIVE_5000");
        full.insert(full.end(), vi, vi + 20);
        writeFile(path, full);
        return path;
    }
};

TEST_F(DetectorTest, DetectStaticImage) {
    std::string path = createStaticJpeg();
    auto result = detectFormat(path, "");
    ASSERT_TRUE(result.has_value());
    EXPECT_EQ(result.value().format, MotionPhotoFormat::STATIC_IMAGE);
    std::remove(path.c_str());
}

TEST_F(DetectorTest, DetectHuaweiDual) {
    std::string path = createHuaweiDualFile();
    auto result = detectFormat(path, "");
    ASSERT_TRUE(result.has_value());
    EXPECT_EQ(result.value().format, MotionPhotoFormat::HUAWEI_DUAL);
    EXPECT_EQ(result.value().file_mode, FileMode::EMBEDDED);
    std::remove(path.c_str());
}

TEST_F(DetectorTest, DetectHuaweiSingle) {
    std::string img_path = test_dir_ + "/huawei_single.jpg";
    std::string vid_path = test_dir_ + "/huawei_single.mp4";
    writeFile(img_path, {0xFF, 0xD8, 0xFF, 0xE0});
    writeFile(vid_path, {0x00, 0x00, 0x00, 0x20, 0x66, 0x74, 0x79, 0x70});

    auto result = detectFormat(img_path, vid_path);
    ASSERT_TRUE(result.has_value());
    EXPECT_EQ(result.value().format, MotionPhotoFormat::HUAWEI_SINGLE);
    EXPECT_EQ(result.value().file_mode, FileMode::SEPARATE);
    EXPECT_EQ(result.value().video_path, vid_path);

    std::remove(img_path.c_str());
    std::remove(vid_path.c_str());
}

TEST_F(DetectorTest, DetectNonexistentFile) {
    auto result = detectFormat("/nonexistent.jpg", "");
    EXPECT_FALSE(result.has_value());
}
