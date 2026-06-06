#include <gtest/gtest.h>
#include "livehub/detector.h"
#include "livehub/converter.h"
#include "livehub/file_utils.h"
#include <chrono>
#include <cstring>
#include <cstdio>

using namespace livehub;

class PerformanceTest : public ::testing::Test {
protected:
    std::string test_dir_;
    void SetUp() override {
        test_dir_ = std::string(std::getenv("TMPDIR") ? std::getenv("TMPDIR") : "/tmp");
    }
    std::string createLargeDualFile(size_t image_kb = 5000, size_t video_kb = 3000) {
        std::string path = test_dir_ + "/perf_dual.jpg";
        std::vector<uint8_t> jpeg(image_kb, 0xAA);
        jpeg[0] = 0xFF; jpeg[1] = 0xD8; jpeg[2] = 0xFF; jpeg[3] = 0xE0;
        std::vector<uint8_t> video(video_kb, 0xBB);

        std::vector<uint8_t> full;
        full.insert(full.end(), jpeg.begin(), jpeg.end());
        full.insert(full.end(), video.begin(), video.end());

        uint32_t video_length = static_cast<uint32_t>(video.size());
        std::vector<uint8_t> version_frame(20, 0x00);
        std::memcpy(version_frame.data(), "v6_f0", 5);
        full.insert(full.end(), version_frame.begin(), version_frame.end());
        std::vector<uint8_t> sight(20, 0x00);
        std::memcpy(sight.data(), "0:0", 3);
        full.insert(full.end(), sight.begin(), sight.end());
        char vi[20]; std::memset(vi, 0, 20);
        snprintf(vi, 20, "LIVE_%04d", video_length);
        full.insert(full.end(), vi, vi + 20);

        writeFile(path, full);
        return path;
    }
};

TEST_F(PerformanceTest, DetectionTimeUnder1Second) {
    std::string path = createLargeDualFile(5000, 3000);

    auto start = std::chrono::high_resolution_clock::now();
    auto result = detectFormat(path, "");
    auto end = std::chrono::high_resolution_clock::now();

    auto ms = std::chrono::duration_cast<std::chrono::milliseconds>(end - start).count();
    EXPECT_LT(ms, 1000) << "Detection took " << ms << "ms";
    ASSERT_TRUE(result.has_value());

    std::remove(path.c_str());
}

TEST_F(PerformanceTest, ConversionTimeUnder5Seconds) {
    std::string path = createLargeDualFile(5000, 3000);
    std::string output = test_dir_ + "/perf_output.jpg";

    auto detect_result = detectFormat(path, "");
    ASSERT_TRUE(detect_result.has_value());

    auto start = std::chrono::high_resolution_clock::now();
    auto result = convertToGoogleMotionPhoto(detect_result.value(), output);
    auto end = std::chrono::high_resolution_clock::now();

    auto ms = std::chrono::duration_cast<std::chrono::milliseconds>(end - start).count();
    EXPECT_LT(ms, 5000) << "Conversion took " << ms << "ms";
    EXPECT_EQ(result, SUCCESS);

    std::remove(path.c_str());
    std::remove(output.c_str());
}
