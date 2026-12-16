#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "stb_image_write.h"

// kernels
#include "gpu/blur.cuh"
#include "gpu/edge_detection.cuh"
#include "gpu/edge_detection_optimized.cuh"
#include "gpu/grayscale.cuh"
#include "cpu/blur.hpp"
#include "cpu/edge_detection.hpp"
#include "cpu/grayscale.hpp"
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

    for (auto _ : state) {
        cpu::blur(h_in.data(), h_out.data(), width, height); 
        benchmark::DoNotOptimize(h_out.data()); 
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

static void CPU_EDGE_DETECTION(benchmark::State& state) {
    std::vector<unsigned char> h_in; // our buffer holding the contents of the image
    int width, height;
    if (!readGray("edge_test.pgm", h_in, width, height)) {
        std::cerr << "Couldn't open image\n"; 
        return; 
    }

    size_t graySize = h_in.size(); 
    size_t outSize = static_cast<size_t>(width) * height; // same as graySize
    std::vector<unsigned char> h_out(outSize); // our buffer to be filled with the modified image 

    for (auto _ : state) {
        cpu::edgeDetection(h_in.data(), h_out.data(), width, height); 
        benchmark::DoNotOptimize(h_in.data()); 
        benchmark::DoNotOptimize(h_out.data()); 
    }
}

static void GPU_EDGE_DETECTION(benchmark::State& state) {
    std::vector<unsigned char> h_in; // our buffer holding the contents of the image
    int width, height;
    if (!readGray("edge_test.pgm", h_in, width, height)) {
        std::cerr << "Couldn't open image\n"; 
        return; 
    }

    size_t graySize = h_in.size(); 
    size_t outSize = static_cast<size_t>(width) * height; // same as graySize
    std::vector<unsigned char> h_out(outSize); // our buffer to be filled with the modified image 

    unsigned char* d_in, *d_out; 
    cudaMalloc(&d_in, graySize);
    cudaMalloc(&d_out, outSize);
    cudaMemcpy(d_in, h_in.data(), graySize, cudaMemcpyHostToDevice); // copy our buffer to the allocated VRAM block


    dim3 block(16, 16); // 16 x 16 threads within a block 
    dim3 grid((width + block.x - 1) / block.x, (height + block.y - 1) / block.y); // assign enough blocks for the image 

    for (auto _ : state) {
        gpu::edgeDetection<<<grid, block>>>(d_in, d_out, width, height); 
        cudaDeviceSynchronize(); 
    }
     cudaMemcpy(h_out.data(), d_out, outSize, cudaMemcpyDeviceToHost); // copy VRAM block back into our cpu buffer 
    cudaFree(d_in); 
    cudaFree(d_out); 
}

static void GPU_EDGE_DETECTION_OPTIMIZED(benchmark::State& state) {
    std::vector<unsigned char> h_in; // our buffer holding the contents of the image
    int width, height;
    if (!readGray("edge_test.pgm", h_in, width, height)) {
        std::cerr << "Couldn't open image\n"; 
        return; 
    }

    size_t graySize = h_in.size(); 
    size_t outSize = static_cast<size_t>(width) * height; // same as graySize
    std::vector<unsigned char> h_out(outSize); // our buffer to be filled with the modified image 

    unsigned char* d_in, *d_out; 
    cudaMalloc(&d_in, graySize);
    cudaMalloc(&d_out, outSize);
    cudaMemcpy(d_in, h_in.data(), graySize, cudaMemcpyHostToDevice); // copy our buffer to the allocated VRAM block


    dim3 block(16, 16); // 16 x 16 threads within a block 
    dim3 grid((width + block.x - 1) / block.x, (height + block.y - 1) / block.y); // assign enough blocks for the image 

    for (auto _ : state) {
        gpu::edgeDetectionOptimized<<<grid, block>>>(d_in, d_out, width, height); 
        cudaDeviceSynchronize(); 
    }
     cudaMemcpy(h_out.data(), d_out, outSize, cudaMemcpyDeviceToHost); // copy VRAM block back into our cpu buffer 
    cudaFree(d_in); 
    cudaFree(d_out); 
}

static void CPU_GRAYSCALE(benchmark::State& state) {
    std::vector<unsigned char> h_in; // buffer that readPPM fills
    int width, height;
    if (!readRGB("sample.ppm", h_in, width, height)) {
        std::cerr << "Couldn't open image\n";
        return;
    }

    size_t graySize = static_cast<size_t>(width) * height;
    std::vector<unsigned char> h_out(graySize);

    for (auto _ : state) {
        cpu::convertRGB(h_in.data(), h_out.data(), width, height);
        benchmark::DoNotOptimize(h_out.data()); 
    }
}

static void GPU_GRAYSCALE(benchmark::State& state) {
    std::vector<unsigned char> h_in; // buffer that readPPM fills
    int width, height;
    if (!readRGB("sample.ppm", h_in, width, height)) {
        std::cerr << "Couldn't open image\n";
        return;
    }

    size_t rgbSize = h_in.size();
    size_t graySize = static_cast<size_t>(width) * height;
    std::vector<unsigned char> h_out(graySize);

    unsigned char *d_in, *d_out;
    cudaMalloc(&d_in, rgbSize);
    cudaMalloc(&d_out, graySize);
    cudaMemcpy(d_in, h_in.data(), rgbSize, cudaMemcpyHostToDevice);

    dim3 block(16, 16);
    dim3 grid((width + block.x - 1) / block.x, (height + block.y - 1) / block.y);
    
    for (auto _ : state) {
        gpu::convertRGB<<<grid, block>>>(d_in, d_out, width, height);
        cudaDeviceSynchronize();
    }
    cudaMemcpy(h_out.data(), d_out, graySize, cudaMemcpyDeviceToHost);
    cudaFree(d_in);
    cudaFree(d_out);
}

BENCHMARK(CPU_BLUR); 
BENCHMARK(GPU_BLUR);
BENCHMARK(CPU_EDGE_DETECTION);
BENCHMARK(GPU_EDGE_DETECTION); 
BENCHMARK(GPU_EDGE_DETECTION_OPTIMIZED); 
BENCHMARK(CPU_GRAYSCALE);
BENCHMARK(GPU_GRAYSCALE); 