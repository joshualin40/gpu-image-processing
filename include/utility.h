#pragma once
#include <string>
#include <vector>
#include <cstdio>

inline bool readPPM(const std::string& file_name, std::vector<unsigned char>& pixels,
                    int& width, int& height) {
    std::string path = std::string(IMAGE_DIR) + file_name;
    FILE* f = fopen(path.c_str(), "rb");
    if (!f) {
        perror(path.c_str());
        return false;
    }

    int maxval;
    if (fscanf(f, "P6 %d %d %d", &width, &height, &maxval) != 3) {
        fclose(f);
        return false;
    }
    fgetc(f);  // single whitespace after header

    pixels.resize(static_cast<size_t>(width) * height * 3);
    size_t got = fread(pixels.data(), 1, pixels.size(), f);
    fclose(f);
    return got == pixels.size();
}