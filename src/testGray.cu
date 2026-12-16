#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "stb_image_write.h"
#include "gpu/grayscale.cuh"
#include "utility.h"

#include <iostream>
#include <vector>

int main() {
    std::vector<unsigned char> h_in; // buffer that readPPM fills
    int width, height;
    if (!readRGB("sample.ppm", h_in, width, height)) {
        std::cerr << "Couldn't open image\n";
        return 1;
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
    gpu::convertRGB<<<grid, block>>>(d_in, d_out, width, height);
    cudaDeviceSynchronize();

    cudaMemcpy(h_out.data(), d_out, graySize, cudaMemcpyDeviceToHost);
    cudaFree(d_in);
    cudaFree(d_out);

    if (!stbi_write_png(IMAGE_DIR_OUT "gray.png", width, height, 1, h_out.data(), width)) {
        std::cerr << "Couldn't write output\n";
        return 1;
    }
    std::cout << "Wrote " << IMAGE_DIR_OUT << "gray.png\n";
    return 0;
}