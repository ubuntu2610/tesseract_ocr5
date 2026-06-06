cmake_minimum_required(VERSION 3.10)
set(PROJECT_NAME "tesseract_ocr_example")
project(${PROJECT_NAME} LANGUAGES CXX)

set(APPLICATION_ID "com.example.tesseract_ocr_example")

# Find Tesseract library
find_package(PkgConfig)
if(PkgConfig_FOUND)
  pkg_check_modules(TESSERACT tesseract)
endif()

compile_flutter_app(${PROJECT_NAME})
