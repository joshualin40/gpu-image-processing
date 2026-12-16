cmake_minimum_required(VERSION 3.18)
project(MyCudaProject LANGUAGES CXX CUDA)

# release/debug build
add_executable(build
    src/testGray.cu
)

target_include_directories(build PRIVATE include)
target_compile_definitions(build PRIVATE IMAGE_DIR_IN="${CMAKE_SOURCE_DIR}/images/input/")
target_compile_definitions(build PRIVATE IMAGE_DIR_OUT="${CMAKE_SOURCE_DIR}/images/output/")

set_target_properties(build PROPERTIES CUDA_ARCHITECTURES "86")

# benchmarking build
include(FetchContent)

FetchContent_Declare(
  googlebenchmark
  GIT_REPOSITORY https://github.com/google/benchmark.git
  GIT_TAG v1.9.1 # Or main
)
set(BENCHMARK_ENABLE_TESTING OFF CACHE BOOL "" FORCE)
set(BENCHMARK_ENABLE_GTEST_TESTS OFF CACHE BOOL "" FORCE)

FetchContent_MakeAvailable(googlebenchmark)

add_executable(benchmarking
    src/benchmark.cu
)

target_include_directories(benchmarking PRIVATE include)
target_link_libraries(benchmarking PRIVATE benchmark::benchmark_main)
target_compile_definitions(benchmarking PRIVATE IMAGE_DIR_IN="${CMAKE_SOURCE_DIR}/images/input/")
target_compile_definitions(benchmarking PRIVATE IMAGE_DIR_OUT="${CMAKE_SOURCE_DIR}/images/output/")

set_target_properties(benchmarking PROPERTIES CUDA_ARCHITECTURES "86")
