#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "stb_image_write.h"
#include "gpu/edge_detection.cuh"
#include "utility.h"

#include <iostream> 
#include <vector> 

int main() {
    std::vector<unsigned char> h_in; // our buffer holding the contents of the image
    int width, height;
    if (!readGray("edge_test.pgm", h_in, width, height)) {
        std::cerr << "Couldn't open image\n"; 
        return 1; 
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
    gpu::edgeDetection<<<grid, block>>>(d_in, d_out, width, height); 

    cudaMemcpy(h_out.data(), d_out, outSize, cudaMemcpyDeviceToHost); // copy VRAM block back into our cpu buffer 
    cudaDeviceSynchronize(); 

    cudaFree(d_in); 
    cudaFree(d_out); 


    if (!stbi_write_png(IMAGE_DIR_OUT "edges.png", width, height, 1, h_out.data(), width)) {
        std::cerr << "Couldn't write output\n";
        return 1;
    }
    std::cout << "Wrote " << IMAGE_DIR_OUT << "edges.png\n";
    return 0;
}