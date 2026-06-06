add_executable(livehub_tests
    test_main.cpp
    test_error_codes.cpp
    test_file_utils.cpp
    test_huawei_dual_parser.cpp
    test_detector.cpp
    test_xmp_writer.cpp
    test_converter.cpp
    test_performance.cpp
)

target_link_libraries(livehub_tests
    livehub_core
    GTest::gtest
    GTest::gtest_main
)

include(GoogleTest)
gtest_discover_tests(livehub_tests)
