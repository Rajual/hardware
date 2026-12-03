# [FEATURE: ffi] windows/CMakeLists.txt
add_subdirectory("${CMAKE_CURRENT_SOURCE_DIR}/../lib/features/ffi/platform/native" "${CMAKE_BINARY_DIR}/fibonacci_ffi")
list(APPEND PLUGIN_BUNDLED_LIBRARIES $<TARGET_FILE:fibonacci>)
