#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "stb_image_write.h"
#include "gpu/blur.cuh"
#include "cpu/blur.hpp"
#include "utility.h"

#include <benchmark/benchmark.h> 
#include <vector> 
#include <iostream>
#include <stdlib.h>

static void CPU_BLUR(benchmark::State& state) {
    std::vector<unsigned char> h_in; // buffer that readPPM fills
    int width, height;
    if (!readGray("inputBlur.pgm", h_in, width, height)) {
        std::cerr << "Couldn't open image\n";
        return;
    }
    
    size_t graySize = h_in.size();
    size_t blurSize = static_cast<size_t>(width) * height;
    std::vector<unsigned char> h_out(blurSize);

    unsigned char *in = static_cast<unsigned char*>(malloc(graySize)); // implicit void* conversion is a compiler error in C++
    unsigned char *out = static_cast<unsigned char*>(malloc(blurSize)); 

    for (auto _ : state) {
        cpu::blur(in, out, width, height); 
        benchmark::DoNotOptimize(in); 
        benchmark::DoNotOptimize(out); 
    }
}

static void GPU_BLUR(benchmark::State& state) {
    std::vector<unsigned char> h_in; // buffer that readPPM fills
    int width, height;
    if (!readGray("inputBlur.pgm", h_in, width, height)) {
        std::cerr << "Couldn't open image\n";
        return;
    }

    size_t graySize = h_in.size();
    size_t blurSize = static_cast<size_t>(width) * height;
    std::vector<unsigned char> h_out(blurSize);

    unsigned char *d_in, *d_out;
    cudaMalloc(&d_in, graySize);
    cudaMalloc(&d_out, blurSize);
    cudaMemcpy(d_in, h_in.data(), graySize, cudaMemcpyHostToDevice);

    dim3 block(16, 16);
    dim3 grid((width + block.x - 1) / block.x, (height + block.y - 1) / block.y);
    
    for (auto _ : state) { // Benchmarking loop
        gpu::blur<<<grid, block>>>(d_in, d_out, width, height);
        cudaDeviceSynchronize(); 
    }

    cudaMemcpy(h_out.data(), d_out, blurSize, cudaMemcpyDeviceToHost);
    cudaFree(d_in);
    cudaFree(d_out);
}


BENCHMARK(CPU_BLUR); 
BENCHMARK(GPU_BLUR);