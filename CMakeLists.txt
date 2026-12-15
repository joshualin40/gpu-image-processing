cmake_minimum_required(VERSION 3.18)
project(MyCudaProject LANGUAGES CXX CUDA)

# Add .cu files directly to your executable or library
add_executable(my_app 
    src/testEdge.cu
)
target_include_directories(my_app PRIVATE include)
target_compile_definitions(my_app PRIVATE IMAGE_DIR_IN="${CMAKE_SOURCE_DIR}/images/input/")
target_compile_definitions(my_app PRIVATE IMAGE_DIR_OUT="${CMAKE_SOURCE_DIR}/images/output/")

# Target specific GPU architectures (e.g., 75 for Turing, 86 for Ampere, 89 for Ada)
set_target_properties(my_app PROPERTIES CUDA_ARCHITECTURES "86")
