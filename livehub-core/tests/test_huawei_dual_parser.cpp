#include <gtest/gtest.h>
#include "livehub/huawei_dual_parser.h"
#include "livehub/file_utils.h"
#include <cstring>
#include <string>
#include <vector>
#include <cstdio>

using namespace livehub;

class HuaweiDualParserTest : public ::testing::Test {
protected:
    std::string test_dir_;
    void SetUp() override {
        test_dir_ = std::string(std::getenv("TMPDIR") ? std::getenv("TMPDIR") : "/tmp");
    }
    std::string createDualFile(uint32_t video_length, const std::string& version_str,
                                const std::string& sight_str, bool with_cinemagraph = false,
                                uint32_t cinema_len = 0) {
        std::string path = test_dir_ + "/huawei_dual_test.jpg";
        std::vector<uint8_t> jpeg_data = {0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x02, 0x00, 0x00};
        std::vector<uint8_t> video_data(video_length, 0x00);

        std::vector<uint8_t> full;
        full.insert(full.end(), jpeg_data.begin(), jpeg_data.end());
        full.insert(full.end(), video_data.begin(), video_data.end());

        if (with_cinemagraph) {
            std::vector<uint8_t> cinema_data(cinema_len, 0xCC);
            full.insert(full.end(), cinema_data.begin(), cinema_data.end());
            uint8_t len_bytes[4];
            len_bytes[0] = (cinema_len >> 24) & 0xFF;
            len_bytes[1] = (cinema_len >> 16) & 0xFF;
            len_bytes[2] = (cinema_len >> 8) & 0xFF;
            len_bytes[3] = cinema_len & 0xFF;
            full.insert(full.end(), len_bytes, len_bytes + 4);
        }

        std::vector<uint8_t> version_frame(20, 0x00);
        std::memcpy(version_frame.data(), version_str.c_str(), version_str.size());
        full.insert(full.end(), version_frame.begin(), version_frame.end());

        std::vector<uint8_t> sight(20, 0x00);
        std::memcpy(sight.data(), sight_str.c_str(), sight_str.size());
        full.insert(full.end(), sight.begin(), sight.end());

        char video_info[20];
        std::memset(video_info, 0, 20);
        snprintf(video_info, 20, "LIVE_%04d", video_length);
        full.insert(full.end(), video_info, video_info + 20);

        writeFile(path, full);
        return path;
    }
    void TearDown() override {
        std::remove((test_dir_ + "/huawei_dual_test.jpg").c_str());
    }
};

TEST_F(HuaweiDualParserTest, ParseV3NoCinemagraph) {
    std::string path = createDualFile(5000, "v3_f31", "0:0");
    auto result = parseHuaweiDualMetadata(path);
    ASSERT_TRUE(result.has_value());
    auto& meta = result.value();
    EXPECT_EQ(meta.video_length, 5000u);
    EXPECT_EQ(meta.version, 3u);
    EXPECT_FALSE(meta.has_cinemagraph);
    EXPECT_EQ(meta.version_string, "v3_f31");
}

TEST_F(HuaweiDualParserTest, ParseV6WithCinemagraph) {
    std::string path = createDualFile(3000, "v6_f0_c", "100:200", true, 60);
    auto result = parseHuaweiDualMetadata(path);
    ASSERT_TRUE(result.has_value());
    auto& meta = result.value();
    EXPECT_EQ(meta.video_length, 3000u);
    EXPECT_EQ(meta.version, 6u);
    EXPECT_TRUE(meta.has_cinemagraph);
    EXPECT_EQ(meta.cinema_length, 60u);
}

TEST_F(HuaweiDualParserTest, ParseNonDualFile) {
    std::string path = test_dir_ + "/static_test.jpg";
    std::vector<uint8_t> data = {0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10};
    for (int i = 0; i < 60; i++) data.push_back(0x00);
    writeFile(path, data);

    auto result = parseHuaweiDualMetadata(path);
    EXPECT_FALSE(result.has_value());
    EXPECT_EQ(result.err().code(), ERR_NOT_MOTION_PHOTO);

    std::remove(path.c_str());
}

TEST_F(HuaweiDualParserTest, ParseFileTooSmall) {
    std::string path = test_dir_ + "/small_test.jpg";
    std::vector<uint8_t> data(30, 0x00);
    writeFile(path, data);

    auto result = parseHuaweiDualMetadata(path);
    EXPECT_FALSE(result.has_value());

    std::remove(path.c_str());
}

TEST_F(HuaweiDualParserTest, ParseNonexistentFile) {
    auto result = parseHuaweiDualMetadata("/nonexistent/file.jpg");
    EXPECT_FALSE(result.has_value());
}
