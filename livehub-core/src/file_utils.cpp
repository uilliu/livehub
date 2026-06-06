#include "livehub/file_utils.h"
#include <fstream>
#include <sys/stat.h>

namespace livehub {

Result<std::vector<uint8_t>> readFile(const std::string& path) {
    std::ifstream f(path, std::ios::binary | std::ios::ate);
    if (!f.is_open()) {
        return Result<std::vector<uint8_t>>::Err(ERR_FILE_NOT_FOUND, path);
    }
    auto size = f.tellg();
    f.seekg(0, std::ios::beg);
    std::vector<uint8_t> buf(static_cast<size_t>(size));
    if (!f.read(reinterpret_cast<char*>(buf.data()), size)) {
        return Result<std::vector<uint8_t>>::Err(ERR_FILE_READ_FAILED, path);
    }
    return Result<std::vector<uint8_t>>::Ok(buf);
}

ErrorCode writeFile(const std::string& path, const std::vector<uint8_t>& data) {
    std::ofstream f(path, std::ios::binary);
    if (!f.is_open()) {
        return ERR_FILE_OPEN_FAILED;
    }
    if (!f.write(reinterpret_cast<const char*>(data.data()), data.size())) {
        return ERR_FILE_WRITE_FAILED;
    }
    return SUCCESS;
}

ErrorCode appendFile(const std::string& path, const std::vector<uint8_t>& data) {
    std::ofstream f(path, std::ios::binary | std::ios::app);
    if (!f.is_open()) {
        return ERR_FILE_OPEN_FAILED;
    }
    if (!f.write(reinterpret_cast<const char*>(data.data()), data.size())) {
        return ERR_FILE_WRITE_FAILED;
    }
    return SUCCESS;
}

Result<int64_t> getFileSize(const std::string& path) {
    struct stat st;
    if (stat(path.c_str(), &st) != 0) {
        return Result<int64_t>::Err(ERR_FILE_NOT_FOUND, path);
    }
    return Result<int64_t>::Ok(static_cast<int64_t>(st.st_size));
}

Result<std::vector<uint8_t>> readFileRange(const std::string& path, int64_t offset, int64_t length) {
    auto file_size = getFileSize(path);
    if (!file_size.has_value()) {
        return Result<std::vector<uint8_t>>::Err(file_size.err().code(), path);
    }
    if (offset < 0 || length < 0 || offset + length > file_size.value()) {
        return Result<std::vector<uint8_t>>::Err(ERR_INVALID_PARAMETER, "range out of bounds");
    }
    std::ifstream f(path, std::ios::binary);
    if (!f.is_open()) {
        return Result<std::vector<uint8_t>>::Err(ERR_FILE_OPEN_FAILED, path);
    }
    f.seekg(offset, std::ios::beg);
    std::vector<uint8_t> buf(static_cast<size_t>(length));
    if (!f.read(reinterpret_cast<char*>(buf.data()), length)) {
        return Result<std::vector<uint8_t>>::Err(ERR_FILE_READ_FAILED, path);
    }
    return Result<std::vector<uint8_t>>::Ok(buf);
}

}  // namespace livehub
