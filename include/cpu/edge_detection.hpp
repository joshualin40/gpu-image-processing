#pragma once 
#include <cmath> 

namespace cpu {
    constexpr int Gx[3][3] = {{-1, 0, 1},
                                {-2, 0, 2},
                                {-1, 0, 1}};

    constexpr int Gy[3][3] = {{-1, -2, -1},
                                { 0,  0,  0},
                                { 1,  2,  1}};

    
    void edgeDetection(unsigned char* input, unsigned char* output, int width, int height) {

        for (int row = 0; row < height; ++row) {
            for (int col = 0; col < width; ++col) {
                if (row < height && col < width) {
                    float gx = 0;
                    float gy = 0; 
                    float mag; 
                    for (int i = -1; i <= 1; ++i) {
                        for (int j = -1; j <= 1; ++j) {
                            int nRow = row + i; 
                            int nCol = col + j; 
                            if (nCol >= 0 && nCol < width && nRow >= 0 && nRow < height) {
                                gx += Gx[i+1][j+1] * input[nRow * width + nCol]; 
                                gy += Gy[i+1][j+1] * input[nRow * width + nCol];  
                            }
                        }
                    }
                    mag = sqrtf(gx * gx + gy * gy); 
                    fminf(mag, 255.0f); // ensure value stays in between 0-255

                    output[row * width + col] = mag; 
                }
            }
        }
    }
}