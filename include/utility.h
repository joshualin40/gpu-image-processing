#pragma once
#include <string>
#include <vector>
#include <cstdio>

inline bool readRGB(const std::string& file_name, std::vector<unsigned char>& pixels,
                    int& width, int& height) {
    std::string path = std::string(IMAGE_DIR_IN) + file_name;
    FILE* f = fopen(path.c_str(), "rb");
    if (!f) {
        perror(path.c_str());
        return false;
    }

    int maxval;
    if (fscanf(f, "P6 %d %d %d", &width, &height, &maxval) != 3) { // if we cannot find 3 input items
        fclose(f);
        return false;
    }
    fgetc(f);  // single whitespace after header

    pixels.resize(static_cast<size_t>(width) * height * 3);
    size_t got = fread(pixels.data(), 1, pixels.size(), f);
    fclose(f);
    return got == pixels.size();
}

inline bool readGray(const std::string& file_name, std::vector<unsigned char>& pixels,
                    int& width, int& height) {
    std::string path = std::string(IMAGE_DIR_IN) + file_name;
    FILE* f = fopen(path.c_str(), "rb");
    if (!f) {
        perror(path.c_str());
        return false;
    }

    int maxval;
    if (fscanf(f, "P5 %d %d %d", &width, &height, &maxval) != 3 || maxval > 255) {
        fclose(f);
        return false;
    }
    fgetc(f);  // single whitespace after header

    pixels.resize(static_cast<size_t>(width) * height);
    size_t got = fread(pixels.data(), 1, pixels.size(), f);
    fclose(f);
    return got == pixels.size();
}