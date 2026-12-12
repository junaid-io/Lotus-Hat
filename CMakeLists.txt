#
# Lotus Injector — a modern DLL injection framework for authorized security research.
# Root build script. See docs/ARCHITECTURE.md for the project layout.
#
cmake_minimum_required(VERSION 3.21)

# ---------------------------------------------------------------------------
# Dependencies are fetched automatically by CMake (FetchContent) — see
# cmake/Dependencies.cmake. No vcpkg, no toolchain file, nothing to install:
# a plain `cmake` configure (CMake GUI / Visual Studio "Open Folder" / CLI)
# downloads spdlog, nlohmann-json, CLI11 and GoogleTest on first configure.
# ---------------------------------------------------------------------------
project(LotusHat
    VERSION 2.0.0
    DESCRIPTION "A modular toolkit for authorized offensive security research"
    HOMEPAGE_URL "https://github.com/junaid-io/Lotus-Hat"
    LANGUAGES CXX)

# ---------------------------------------------------------------------------
# Global settings
# ---------------------------------------------------------------------------
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE "Release" CACHE STRING "" FORCE)
endif()

set_property(GLOBAL PROPERTY USE_FOLDERS ON)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")

# Lotus targets Windows only: the whole point is the Win32 process/memory API.
if(NOT WIN32)
    message(FATAL_ERROR
        "Lotus Injector targets Windows. Configure with the MSVC toolchain "
        "(Visual Studio 2022 or newer). See README.md for build instructions.")
endif()

if(MSVC)
    add_compile_options(/W4 /permissive- /MP /Zc:__cplusplus /utf-8 /EHsc)
    add_compile_definitions(
        _CRT_SECURE_NO_WARNINGS
        WIN32_LEAN_AND_MEAN
        NOMINMAX
        UNICODE
        _UNICODE)
    # The manual-map loader stub is copied into the target by taking the address
    # of a function; incremental-link thunks would copy a jump, not the code.
    add_link_options(/INCREMENTAL:NO)
endif()

# ---------------------------------------------------------------------------
# Options
# ---------------------------------------------------------------------------
# The native ABI DLL is the boundary the C# (WPF) shell consumes — always built.
option(LOTUS_BUILD_CAPI    "Build the C ABI DLL (LotusHatCore.dll) for the shell" ON)
option(LOTUS_BUILD_CLI     "Build the command-line front-end"                     ON)
option(LOTUS_BUILD_DEMO    "Build the benign demo payload DLL"                    ON)
option(LOTUS_BUILD_TESTS   "Build unit tests (GoogleTest)"                        ON)
# The Dear ImGui GUI is kept as an optional reference UI; the shipping GUI is the
# C# WPF shell (built from the .NET solution in src/shell).
option(LOTUS_BUILD_IMGUI_GUI "Build the legacy Dear ImGui reference UI"           OFF)

# ---------------------------------------------------------------------------
# Fetch third-party libraries (spdlog, nlohmann-json, CLI11, GoogleTest).
# ---------------------------------------------------------------------------
include(cmake/Dependencies.cmake)

# ---------------------------------------------------------------------------
# Targets
# ---------------------------------------------------------------------------
add_subdirectory(src/core)

if(LOTUS_BUILD_CAPI)
    add_subdirectory(src/capi)
endif()

# Build the demo payload before the GUI so the GUI can stage it post-build.
if(LOTUS_BUILD_DEMO)
    add_subdirectory(payloads/demo_dll)
endif()

if(LOTUS_BUILD_IMGUI_GUI)
    add_subdirectory(src/gui)
endif()

if(LOTUS_BUILD_CLI)
    add_subdirectory(src/cli)
endif()

if(LOTUS_BUILD_TESTS)
    enable_testing()
    add_subdirectory(tests)
endif()

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
message(STATUS "")
message(STATUS "LotusHat ${PROJECT_VERSION}")
message(STATUS "  Native C ABI DLL ... ${LOTUS_BUILD_CAPI}")
message(STATUS "  CLI front-end ...... ${LOTUS_BUILD_CLI}")
message(STATUS "  Demo payload DLL ... ${LOTUS_BUILD_DEMO}")
message(STATUS "  Legacy ImGui GUI ... ${LOTUS_BUILD_IMGUI_GUI}")
message(STATUS "  Unit tests ......... ${LOTUS_BUILD_TESTS}")
message(STATUS "  C# WPF shell ....... build from src/shell with 'dotnet build'")
message(STATUS "")
