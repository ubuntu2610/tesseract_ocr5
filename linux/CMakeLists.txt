# The Flutter FFI plugin for Tesseract OCR (Linux)

cmake_minimum_required(VERSION 3.14)
set(PROJECT_NAME "tesseract_ocr")
project(${PROJECT_NAME} LANGUAGES CXX)

# This plugin uses dart:ffi, so no C/C++ code is needed for the plugin itself.
# The user must have libtesseract.so installed on the system.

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

# Link against system Tesseract library if available
find_package(PkgConfig)
if(PkgConfig_FOUND)
  pkg_check_modules(TESSERACT tesseract)
  if(TESSERACT_FOUND)
    target_include_directories(${PROJECT_NAME} PRIVATE ${TESSERACT_INCLUDE_DIRS})
    target_link_libraries(${PROJECT_NAME} PRIVATE ${TESSERACT_LIBRARIES})
  endif()
endif()
