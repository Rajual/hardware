cmake_minimum_required(VERSION 3.13)
project(temperature_ffi LANGUAGES C)

add_library(temperature SHARED
  temperature.c
)

set_target_properties(temperature PROPERTIES
  PUBLIC_HEADER temperature.h
  OUTPUT_NAME "temperature"
)
