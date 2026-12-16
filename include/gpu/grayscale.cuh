#pragma once

namespace gpu {
    // unsigned char is a 1-byte integer type
    __global__ 
    void convertRGB(unsigned char* input, unsigned char* output, int width, int height) {
        int col = blockIdx.x * blockDim.x + threadIdx.x; 
        int row = blockIdx.y * blockDim.y + threadIdx.y; 

        if (col < width && row < height) {
            int grayOffset = row * width + col; 

            unsigned char r = input[grayOffset * 3]; 
            unsigned char g = input[grayOffset * 3  + 1]; 
            unsigned char b = input[grayOffset * 3 + 2];
            unsigned char gray = 0.299 * r + 0.587 * g + 0.114 * b; 
            output[grayOffset] = gray; 
        }
    }
}