#include <gtest/gtest.h>
#include "livehub/converter.h"
#include "livehub/detector.h"
#include "livehub/file_utils.h"
#include <cstring>
#include <cstdio>

using namespace livehub;

class ConverterTest : public ::testing::Test {
protected:
    std::string test_dir_;
    void SetUp() override {
        test_dir_ = std::string(std::getenv("TMPDIR") ? std::getenv("TMPDIR") : "/tmp");
    }
    void createHuaweiSingleFiles() {
        std::string img = test_dir_ + "/single_img.jpg";
        std::string vid = test_dir_ + "/single_vid.mp4";
        std::vector<uint8_t> jpeg = {0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x02, 0x00, 0x00};
        for (int i = 0; i < 100; i++) jpeg.push_back(0xAA);
        writeFile(img, jpeg);
        writeFile(vid, {0x00, 0x00, 0x00, 0x20, 0x66, 0x74, 0x79, 0x70, 0x69, 0x73, 0x6F, 0x6D});
    }
    std::string createHuaweiDualFile() {
        std::string path = test_dir_ + "/dual_img.jpg";
        std::vector<uint8_t> jpeg = {0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x02, 0x00, 0x00};
        for (int i = 0; i < 100; i++) jpeg.push_back(0xAA);
        std::vector<uint8_t> video(5000, 0xBB);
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

TEST_F(ConverterTest, ConvertHuaweiSingleToGoogle) {
    createHuaweiSingleFiles();
    std::string img = test_dir_ + "/single_img.jpg";
    std::string vid = test_dir_ + "/single_vid.mp4";
    std::string output = test_dir_ + "/output_google.jpg";

    auto detect_result = detectFormat(img, vid);
    ASSERT_TRUE(detect_result.has_value());

    auto result = convertToGoogleMotionPhoto(detect_result.value(), output);
    ASSERT_EQ(result, SUCCESS);

    auto output_data = readFile(output);
    ASSERT_TRUE(output_data.has_value());
    EXPECT_GT(output_data.value().size(), 100u);
    EXPECT_EQ(output_data.value()[0], 0xFF);
    EXPECT_EQ(output_data.value()[1], 0xD8);

    std::remove(img.c_str());
    std::remove(vid.c_str());
    std::remove(output.c_str());
}

TEST_F(ConverterTest, ConvertHuaweiDualToGoogle) {
    std::string img = createHuaweiDualFile();
    std::string output = test_dir_ + "/output_dual_google.jpg";

    auto detect_result = detectFormat(img, "");
    ASSERT_TRUE(detect_result.has_value());
    ASSERT_EQ(detect_result.value().format, MotionPhotoFormat::HUAWEI_DUAL);

    auto result = convertToGoogleMotionPhoto(detect_result.value(), output);
    ASSERT_EQ(result, SUCCESS);

    auto output_data = readFile(output);
    ASSERT_TRUE(output_data.has_value());
    EXPECT_GT(output_data.value().size(), 100u);
    EXPECT_EQ(output_data.value()[0], 0xFF);
    EXPECT_EQ(output_data.value()[1], 0xD8);

    std::remove(img.c_str());
    std::remove(output.c_str());
}
