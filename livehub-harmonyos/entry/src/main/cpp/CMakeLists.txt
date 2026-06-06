cmake_minimum_required(VERSION 3.10)
project(livehub_native)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(LIVEHUB_CORE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../../../../../../livehub/livehub-core")

add_library(livehub_native SHARED
    napi_init.cpp
    napi_bridge.cpp
    napi_detect.cpp
    napi_convert.cpp
    napi_test_data.cpp
)

target_include_directories(livehub_native PRIVATE
    ${LIVEHUB_CORE_DIR}/include
)

target_sources(livehub_native PRIVATE
    ${LIVEHUB_CORE_DIR}/src/detector.cpp
    ${LIVEHUB_CORE_DIR}/src/huawei_single_detector.cpp
    ${LIVEHUB_CORE_DIR}/src/huawei_dual_detector.cpp
    ${LIVEHUB_CORE_DIR}/src/huawei_to_google.cpp
    ${LIVEHUB_CORE_DIR}/src/xmp_writer.cpp
    ${LIVEHUB_CORE_DIR}/src/huawei_dual_parser.cpp
    ${LIVEHUB_CORE_DIR}/src/file_utils.cpp
    ${LIVEHUB_CORE_DIR}/src/error_codes.cpp
    ${LIVEHUB_CORE_DIR}/src/error.cpp
    ${LIVEHUB_CORE_DIR}/src/test_data_provider.cpp
)

target_link_libraries(livehub_native PUBLIC
    libace_napi.z.so
    libhilog_ndk.z.so
)
