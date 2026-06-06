cmake_minimum_required(VERSION 3.10)
project(livehub-core VERSION 1.0.0 LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

option(LIVEHUB_ENABLE_TESTS "Enable unit tests" ON)

set(LIVEHUB_CORE_SOURCES
    src/detector.cpp
    src/huawei_single_detector.cpp
    src/huawei_dual_detector.cpp
    src/huawei_to_google.cpp
    src/xmp_writer.cpp
    src/huawei_dual_parser.cpp
    src/file_utils.cpp
    src/error_codes.cpp
    src/error.cpp
    src/test_data_provider.cpp
)

add_library(livehub_core STATIC ${LIVEHUB_CORE_SOURCES})

target_include_directories(livehub_core PUBLIC
    ${CMAKE_CURRENT_SOURCE_DIR}/include
)

if(LIVEHUB_ENABLE_TESTS)
    enable_testing()
    include(FetchContent)
    FetchContent_Declare(
        googletest
        GIT_REPOSITORY https://github.com/google/googletest.git
        GIT_TAG        v1.14.0
    )
    set(gtest_force_shared_crt ON CACHE BOOL "" FORCE)
    FetchContent_MakeAvailable(googletest)
    add_subdirectory(tests)
endif()
