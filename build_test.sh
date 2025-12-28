#!/bin/bash
set -e

WORK_DIR=$(pwd)
INSTALL_DIR="$WORK_DIR/install"
SRC_FILE="test_opencv.cpp"
OUT_FILE="test_opencv_app"

if [ ! -d "$INSTALL_DIR" ]; then
    echo "Error: Install directory not found. Please run build_opencv.sh first."
    exit 1
fi

echo "Compiling test application..."

loongarch64-linux-gnu-g++ "$SRC_FILE" -o "$OUT_FILE" \
    -I"$INSTALL_DIR/include/opencv4" \
    -L"$INSTALL_DIR/lib" \
    -lopencv_core -lopencv_imgcodecs -lopencv_imgproc \
    -Wl,-rpath-link,"$INSTALL_DIR/lib"

echo "Compilation successful: $OUT_FILE"
