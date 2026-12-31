#pragma once 

namespace cpu {
    void convertRGB(unsigned char* input, unsigned char* output, int width, int height) {
        for (int row = 0; row < height; ++row) {
            for (int col = 0; col < width; ++col) {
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
    }
}