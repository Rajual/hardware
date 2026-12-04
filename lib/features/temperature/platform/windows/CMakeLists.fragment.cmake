# [FEATURE: temperature] windows/CMakeLists.txt & windows/runner/CMakeLists.txt
add_subdirectory("${CMAKE_CURRENT_SOURCE_DIR}/../lib/features/temperature/platform/native" "${CMAKE_BINARY_DIR}/temperature_ffi")
list(APPEND PLUGIN_BUNDLED_LIBRARIES $<TARGET_FILE:temperature>)
