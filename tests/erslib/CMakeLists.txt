cmake_minimum_required(VERSION 3.30)
project(test_erslib LANGUAGES CXX)

find_package(erslib CONFIG REQUIRED)

add_executable(test_erslib main.cpp)
target_link_libraries(test_erslib PRIVATE erslib::core)
