#pragma once
#include <cmath>

namespace gpu {
    #define SOBEL_RADIUS 1
    #define IN_TILE_DIM 16
    #define OUT_TILE_DIM (IN_TILE_DIM - 2 * SOBEL_RADIUS)

    // all thread in a block collaboratively loading the entire input tile
    // to the shared memory, then calculating the elements of the output tile by 
    // accessing the input elements form the shared memroy

    __global__
    void edgeDetectionOptimized(unsigned char* input, unsigned char* output, int width, int height) {
        // one block per output tile, one thread per input tile pixel
        int col = blockIdx.x * OUT_TILE_DIM + threadIdx.x - SOBEL_RADIUS;  
        int row = blockIdx.y * OUT_TILE_DIM + threadIdx.y - SOBEL_RADIUS; 
        // The number of threads in a block is IN_TILE_DIM, which is larger than OUT_TILE_DIM,
        // so we can access all the input tile pixels. We subtract R so the extra 
        // threads are split evenly, with R halo pixels on each side of the output tile.
        
        __shared__ unsigned char input_s[IN_TILE_DIM][IN_TILE_DIM]; 
        // calculate the threads respective input tile element: 
        if (row < height && row >= 0 && col < width && col >= 0) 
            input_s[threadIdx.y][threadIdx.x] = input[row * width + col]; 
        else    
            input_s[threadIdx.y][threadIdx.x] = 0; // ghost cell = 0 

        __syncthreads(); // sync all threads to make sure all threads load first
        
        int tileCol = threadIdx.x - SOBEL_RADIUS; 
        int tileRow = threadIdx.y - SOBEL_RADIUS;
        if (row < 0 || row >= height || col < 0 || col >= width ||
            tileRow < 0 || tileRow >= height || tileCol < 0 || tileCol >= width)
            return; // turn off unused threads
        
        float gx = 0;
        float gy = 0; 
        float mag; 
        for (int i = -1; i <= 1; ++i) {
            for (int j = -1; j <= 1; ++j) {
                gx += Gx[i+1][j+1] * input_s[tileRow + i][tileCol + j]; 
                gy += Gy[i+1][j+1] * input_s[tileRow + i][tileCol + j];
            }
        }

        mag = sqrtf(gx * gx + gy * gy); 
        fminf(mag, 255.0f); // ensure value stays in between 0-255

        output[row * width + col] = mag; 
    }
}