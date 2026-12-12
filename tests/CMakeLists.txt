# ---------------------------------------------------------------------------
# Unit tests (GoogleTest). Cover the pure, host-independent logic: the method
# registry, config (de)serialisation, the PE parser, and string helpers, plus a
# light self-process integration check.
# ---------------------------------------------------------------------------
# GoogleTest comes from FetchContent (see cmake/Dependencies.cmake).

add_executable(lotus_tests
    test_injection_method.cpp
    test_config.cpp
    test_pe_image.cpp
    test_string_and_process.cpp
)

target_link_libraries(lotus_tests PRIVATE
    lotus::core
    GTest::gtest
    GTest::gtest_main
)

set_target_properties(lotus_tests PROPERTIES FOLDER "lotus")

include(GoogleTest)
gtest_discover_tests(lotus_tests)
