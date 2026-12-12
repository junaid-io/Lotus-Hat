# ---------------------------------------------------------------------------
# Third-party dependencies, fetched and built by CMake itself (FetchContent).
#
# This replaces vcpkg: a plain `cmake` configure downloads and builds these on
# first run — no package manager, no toolchain file, no manual install. They are
# pinned to specific release tags for reproducibility and cached under build/_deps.
#
# Targets provided (same names the rest of the build links against):
#   spdlog::spdlog   nlohmann_json::nlohmann_json   CLI11::CLI11
#   GTest::gtest     GTest::gtest_main
# ---------------------------------------------------------------------------
include(FetchContent)

FetchContent_Declare(nlohmann_json
    GIT_REPOSITORY https://github.com/nlohmann/json
    GIT_TAG        v3.11.3
    GIT_SHALLOW    TRUE)

FetchContent_Declare(spdlog
    GIT_REPOSITORY https://github.com/gabime/spdlog
    GIT_TAG        v1.14.1
    GIT_SHALLOW    TRUE)

FetchContent_Declare(cli11
    GIT_REPOSITORY https://github.com/CLIUtils/CLI11
    GIT_TAG        v2.4.2
    GIT_SHALLOW    TRUE)

FetchContent_Declare(googletest
    GIT_REPOSITORY https://github.com/google/googletest
    GIT_TAG        v1.14.0
    GIT_SHALLOW    TRUE)

# Trim what the dependencies build, and match our dynamic CRT (/MD) on MSVC.
set(JSON_BuildTests      OFF CACHE INTERNAL "")
set(SPDLOG_INSTALL       OFF CACHE INTERNAL "")
set(CLI11_BUILD_TESTS    OFF CACHE INTERNAL "")
set(CLI11_BUILD_EXAMPLES OFF CACHE INTERNAL "")
set(INSTALL_GTEST        OFF CACHE BOOL "" FORCE)
set(gtest_force_shared_crt ON CACHE BOOL "" FORCE)

FetchContent_MakeAvailable(nlohmann_json spdlog cli11 googletest)
