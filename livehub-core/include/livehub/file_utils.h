#pragma once

#include "livehub/error.h"
#include <cstdint>
#include <string>
#include <vector>

namespace livehub {

template<typename T>
struct Result {
    bool ok = false;
    T data{};
    Error error{Error::invalidParameter("unset")};

    static Result<T> Ok(const T& val) { return {true, val, Error::invalidParameter("")}; }
    static Result<T> Err(Error e) { return {false, T{}, e}; }
    static Result<T> Err(ErrorCode code, const std::string& ctx = "") {
        return {false, T{}, Error(code, LEVEL_ERROR, ctx)};
    }

    bool has_value() const { return ok; }
    const T& value() const { return data; }
    const Error& err() const { return error; }
    explicit operator bool() const { return ok; }
};

Result<std::vector<uint8_t>> readFile(const std::string& path);
ErrorCode writeFile(const std::string& path, const std::vector<uint8_t>& data);
ErrorCode appendFile(const std::string& path, const std::vector<uint8_t>& data);
Result<int64_t> getFileSize(const std::string& path);
Result<std::vector<uint8_t>> readFileRange(const std::string& path, int64_t offset, int64_t length);

}  // namespace livehub
