#include <gtest/gtest.h>
#include "livehub/file_utils.h"
#include <fstream>
#include <cstdio>

using namespace livehub;

class FileUtilsTest : public ::testing::Test {
protected:
    void SetUp() override {
        test_dir_ = std::string(std::getenv("TMPDIR") ? std::getenv("TMPDIR") : "/tmp");
        test_file_ = test_dir_ + "/livehub_test_file.bin";
    }
    void TearDown() override {
        std::remove(test_file_.c_str());
    }
    std::string test_dir_;
    std::string test_file_;
};

TEST_F(FileUtilsTest, WriteAndReadFile) {
    std::vector<uint8_t> data = {0x01, 0x02, 0x03, 0x04, 0x05};
    ASSERT_EQ(writeFile(test_file_, data), SUCCESS);

    auto result = readFile(test_file_);
    ASSERT_TRUE(result.has_value());
    EXPECT_EQ(result.value(), data);
}

TEST_F(FileUtilsTest, ReadNonexistentFile) {
    auto result = readFile("/nonexistent/path/file.bin");
    EXPECT_FALSE(result.has_value());
    EXPECT_EQ(result.err().code(), ERR_FILE_NOT_FOUND);
}

TEST_F(FileUtilsTest, GetFileSize) {
    std::vector<uint8_t> data(1024, 0xAB);
    writeFile(test_file_, data);

    auto size = getFileSize(test_file_);
    ASSERT_TRUE(size.has_value());
    EXPECT_EQ(size.value(), 1024);
}

TEST_F(FileUtilsTest, GetFileSizeNonexistent) {
    auto size = getFileSize("/nonexistent/path");
    EXPECT_FALSE(size.has_value());
}

TEST_F(FileUtilsTest, AppendFile) {
    std::vector<uint8_t> data1 = {0x01, 0x02};
    std::vector<uint8_t> data2 = {0x03, 0x04};
    writeFile(test_file_, data1);
    ASSERT_EQ(appendFile(test_file_, data2), SUCCESS);

    auto result = readFile(test_file_);
    ASSERT_TRUE(result.has_value());
    EXPECT_EQ(result.value().size(), 4u);
    EXPECT_EQ(result.value()[2], 0x03);
}

TEST_F(FileUtilsTest, ReadFileRange) {
    std::vector<uint8_t> data = {0x01, 0x02, 0x03, 0x04, 0x05};
    writeFile(test_file_, data);

    auto result = readFileRange(test_file_, 1, 3);
    ASSERT_TRUE(result.has_value());
    std::vector<uint8_t> expected = {0x02, 0x03, 0x04};
    EXPECT_EQ(result.value(), expected);
}

TEST_F(FileUtilsTest, ReadFileRangePastEnd) {
    std::vector<uint8_t> data = {0x01, 0x02};
    writeFile(test_file_, data);

    auto result = readFileRange(test_file_, 0, 100);
    EXPECT_FALSE(result.has_value());
}
