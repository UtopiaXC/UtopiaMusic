cmake_minimum_required(VERSION 3.14)
project(utopia_setup_sfx LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_executable(utopia_setup_sfx WIN32
  main.cpp
  sfx.rc
)

target_compile_definitions(utopia_setup_sfx PRIVATE
  UNICODE
  _UNICODE
  WIN32_LEAN_AND_MEAN
  NOMINMAX
)

if(MSVC)
  target_compile_options(utopia_setup_sfx PRIVATE /W3 /O2 /MT)
endif()
