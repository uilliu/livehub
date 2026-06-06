#include <gtest/gtest.h>
#include "livehub/xmp_writer.h"
#include "livehub/file_utils.h"
#include <cstring>
#include <cstdio>

using namespace livehub;

class XmpWriterTest : public ::testing::Test {
protected:
    std::string test_dir_;
    void SetUp() override {
        test_dir_ = std::string(std::getenv("TMPDIR") ? std::getenv("TMPDIR") : "/tmp");
    }
};

TEST_F(XmpWriterTest, BuildGCameraXmp) {
    std::string xmp = buildGCameraXmp(12345);
    EXPECT_NE(xmp.find("GCamera:MotionPhoto"), std::string::npos);
    EXPECT_NE(xmp.find("MotionPhotoVersion"), std::string::npos);
    EXPECT_NE(xmp.find("MotionPhotoOffset"), std::string::npos);
    EXPECT_NE(xmp.find("12345"), std::string::npos);
}

TEST_F(XmpWriterTest, InsertXmpIntoJpeg) {
    std::string path = test_dir_ + "/xmp_test.jpg";
    std::vector<uint8_t> jpeg;
    jpeg.push_back(0xFF); jpeg.push_back(0xD8);
    jpeg.push_back(0xFF); jpeg.push_back(0xE1);
    jpeg.push_back(0x00); jpeg.push_back(0x02);
    jpeg.push_back(0x00); jpeg.push_back(0x00);
    for (int i = 0; i < 50; i++) jpeg.push_back(0xAA);
    writeFile(path, jpeg);

    std::string xmp = buildGCameraXmp(5000);
    auto result = insertXmpIntoJpeg(path, xmp);
    ASSERT_EQ(result, SUCCESS);

    auto read_back = readFile(path);
    ASSERT_TRUE(read_back.has_value());
    auto& data = read_back.value();

    EXPECT_EQ(data[0], 0xFF);
    EXPECT_EQ(data[1], 0xD8);
    EXPECT_GT(data.size(), jpeg.size());

    std::remove(path.c_str());
}

TEST_F(XmpWriterTest, InsertXmpIntoNonJpeg) {
    std::string path = test_dir_ + "/not_jpeg.bin";
    writeFile(path, {0x00, 0x01, 0x02, 0x03});

    std::string xmp = buildGCameraXmp(5000);
    auto result = insertXmpIntoJpeg(path, xmp);
    EXPECT_EQ(result, ERR_JPEG_PARSE_FAILED);

    std::remove(path.c_str());
}
