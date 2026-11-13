cmake_minimum_required(VERSION 3.10)
project(fibonacci LANGUAGES C)

# Biblioteca compartida `libfibonacci` / `fibonacci.dll` cargada con
# DynamicLibrary.open desde Dart (Req. 11.6).
add_library(fibonacci SHARED fibonacci.c)
set_target_properties(fibonacci PROPERTIES C_VISIBILITY_PRESET default)
