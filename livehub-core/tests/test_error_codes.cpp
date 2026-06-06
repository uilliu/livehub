#include <gtest/gtest.h>
#include "livehub/error_codes.h"
#include "livehub/error.h"

using namespace livehub;

TEST(ErrorCodeTest, ErrorCodeToStringKnownCodes) {
    EXPECT_STREQ(errorCodeToString(SUCCESS), "Success");
    EXPECT_STREQ(errorCodeToString(ERR_FILE_NOT_FOUND), "File not found");
    EXPECT_STREQ(errorCodeToString(ERR_NOT_MOTION_PHOTO), "Not a motion photo");
    EXPECT_STREQ(errorCodeToString(ERR_CONVERT_FAILED), "Conversion failed");
    EXPECT_STREQ(errorCodeToString(ERR_UNKNOWN), "Unknown error");
}

TEST(ErrorCodeTest, ErrorCodeToStringUnknownCode) {
    const char* result = errorCodeToString(static_cast<ErrorCode>(99999));
    EXPECT_NE(result, nullptr);
    EXPECT_STRNE(result, "");
}

TEST(ErrorTest, FactoryMethods) {
    auto e1 = Error::fileNotFound("/tmp/test.jpg");
    EXPECT_EQ(e1.code(), ERR_FILE_NOT_FOUND);
    EXPECT_EQ(e1.level(), LEVEL_ERROR);
    EXPECT_EQ(e1.context(), "/tmp/test.jpg");
    EXPECT_FALSE(e1.isRecoverable());

    auto e2 = Error::notMotionPhoto();
    EXPECT_EQ(e2.code(), ERR_NOT_MOTION_PHOTO);
    EXPECT_EQ(e2.level(), LEVEL_WARNING);
    EXPECT_TRUE(e2.isRecoverable());

    auto e3 = Error::memoryInsufficient();
    EXPECT_EQ(e3.code(), ERR_MEMORY_ALLOC_FAILED);
    EXPECT_EQ(e3.level(), LEVEL_CRITICAL);
    EXPECT_FALSE(e3.isRecoverable());
}

TEST(ErrorTest, WhatReturnsMessage) {
    auto e = Error::fileNotFound("/tmp/test.jpg");
    EXPECT_NE(std::string(e.what()).find("File not found"), std::string::npos);
}

TEST(ErrorTest, IsRuntimeError) {
    EXPECT_THROW(throw Error::fileNotFound("x"), std::runtime_error);
}
