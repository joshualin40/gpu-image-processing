#pragma once

namespace gpu {
    __global__
    void blur(unsigned char* input, unsigned char* output, int width, int height) { // width and height are the dimensions of the input image
        const int R = 1; 

        int row = blockDim.y * blockIdx.y + threadIdx.y; 
        int col = blockDim.x * blockIdx.x + threadIdx.x; 
        if (row < height && col < width) {
            float tileSum = 0;
            size_t count = 0; 
            for (int i = -R; i <= R; ++i) { 
                for (int j = -R; j <= R; ++j) {
                    int nRow = row + i;
                    int nCol = col + j;

                    if (nRow < height && nRow >= 0 && nCol < width && nCol >= 0) {
                        tileSum += input[nRow * width + nCol]; 
                        count++; 
                    }
                }
            }
            float outputValue = tileSum / count;
            output[row * width + col] = outputValue; 
        }
    }
}