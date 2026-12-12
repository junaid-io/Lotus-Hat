# ---------------------------------------------------------------------------
# lotus-cli — scriptable front-end over the same engine.
# ---------------------------------------------------------------------------
# CLI11 comes from FetchContent (see cmake/Dependencies.cmake).

add_executable(lotus_cli main.cpp)

target_link_libraries(lotus_cli PRIVATE
    lotus::core
    CLI11::CLI11
)

set_target_properties(lotus_cli PROPERTIES
    OUTPUT_NAME "lotus-cli"
    FOLDER "lotus"
)
