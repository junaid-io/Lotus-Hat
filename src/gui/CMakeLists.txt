# ---------------------------------------------------------------------------
# lotus_gui — legacy Dear ImGui + Direct3D 11 reference UI (optional; the
# shipping GUI is the C# WPF shell). Dear ImGui is fetched and built from
# source here (no package manager needed).
# ---------------------------------------------------------------------------
include(FetchContent)
FetchContent_Declare(imgui
    GIT_REPOSITORY https://github.com/ocornut/imgui
    GIT_TAG        docking
    GIT_SHALLOW    TRUE)

# Dear ImGui ships no CMakeLists, so populate the sources and build them here.
FetchContent_GetProperties(imgui)
if(NOT imgui_POPULATED)
    FetchContent_Populate(imgui)
endif()

add_library(imgui_lib STATIC
    ${imgui_SOURCE_DIR}/imgui.cpp
    ${imgui_SOURCE_DIR}/imgui_draw.cpp
    ${imgui_SOURCE_DIR}/imgui_tables.cpp
    ${imgui_SOURCE_DIR}/imgui_widgets.cpp
    ${imgui_SOURCE_DIR}/backends/imgui_impl_win32.cpp
    ${imgui_SOURCE_DIR}/backends/imgui_impl_dx11.cpp
)
target_include_directories(imgui_lib PUBLIC
    ${imgui_SOURCE_DIR} ${imgui_SOURCE_DIR}/backends)
target_link_libraries(imgui_lib PUBLIC d3d11 dxgi)
set_target_properties(imgui_lib PROPERTIES FOLDER "lotus")

add_executable(lotus_gui WIN32
    main.cpp
    Application.cpp
    InjectorUI.cpp
    Theme.cpp
    resources/app.rc
)

target_include_directories(lotus_gui PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

target_link_libraries(lotus_gui PRIVATE
    lotus::core
    imgui_lib
    d3d11
    dxgi
    dwmapi      # dark title bar
    comdlg32    # GetOpenFileName
)

set_target_properties(lotus_gui PROPERTIES
    OUTPUT_NAME "LotusHat-ImGui"
    FOLDER "lotus"
)

# Copy the demo DLL next to the GUI so the sample payload is ready to inject.
if(TARGET lotus_demo_dll)
    add_custom_command(TARGET lotus_gui POST_BUILD
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
            $<TARGET_FILE:lotus_demo_dll> $<TARGET_FILE_DIR:lotus_gui>
        COMMENT "Staging demo payload next to the GUI")
endif()
