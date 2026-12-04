cmake_minimum_required(VERSION 3.13)
project(hardware_native LANGUAGES C)

# [FEATURE: ffi] Módulo FFI de Fibonacci (libfibonacci.so)
add_subdirectory(
  "${CMAKE_CURRENT_SOURCE_DIR}/../../lib/features/ffi/platform/native"
  "${CMAKE_CURRENT_BINARY_DIR}/fibonacci_ffi"
)

# [FEATURE: temperature] Módulo FFI de temperatura (libtemperature.so)
add_subdirectory(
  "${CMAKE_CURRENT_SOURCE_DIR}/../../lib/features/temperature/platform/native"
  "${CMAKE_CURRENT_BINARY_DIR}/temperature_ffi"
)
