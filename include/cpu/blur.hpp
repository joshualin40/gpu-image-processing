#pragma once

namespace cpu {
    void blur(unsigned char* input, unsigned char* output, int width, int height) { // width and height are the dimensions of the input image
        const int R = 1; 

        for (int row = 0; row < height; ++row) {
            for (int col = 0; col < width; ++col) {
                float tileSum = 0;
                size_t count = 0; 
                for (int i = -SOBEL_RADIUS; i <= SOBEL_RADIUS; ++i) { 
                    for (int j = -SOBEL_RADIUS; j <= SOBEL_RADIUS; ++j) {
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
} 