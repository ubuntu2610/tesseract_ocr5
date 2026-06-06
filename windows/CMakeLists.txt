# The Flutter FFI plugin for Tesseract OCR (Windows)
# This file tells Flutter how to build the FFI plugin stub on Windows.

cmake_minimum_required(VERSION 3.14)
set(PROJECT_NAME "tesseract_ocr")
project(${PROJECT_NAME} LANGUAGES CXX)

# This plugin uses dart:ffi, so no C/C++ code is needed for the plugin itself.
# The user must have tesseract.dll and leptonica.dll available on the system.

# Add a stub library to satisfy the Flutter FFI plugin structure
add_library(${PROJECT_NAME} SHARED
  "tesseract_ocr_plugin.cpp"
)

apply_standard_settings(${PROJECT_NAME})
set_target_properties(${PROJECT_NAME} PROPERTIES
  CXX_VISIBILITY_PRESET hidden)
target_compile_definitions(${PROJECT_NAME} PRIVATE
  FLUTTER_PLUGIN_IMPL)
target_include_directories(${PROJECT_NAME} INTERFACE
  "${CMAKE_CURRENT_SOURCE_DIR}/include")
target_link_libraries(${PROJECT_NAME} PRIVATE flutter flutter_wrapper_plugin)

# List absolute paths to the dependent libraries that this plugin
# needs to be linked against on Windows.
# The Tesseract and Leptonica DLLs should be in the user's PATH or
# in the same directory as the executable.
