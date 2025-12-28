#!/bin/bash
set -e

# Define paths
WORK_DIR=$(pwd)
SRC_DIR="$WORK_DIR/opencv"
BUILD_DIR="$WORK_DIR/build"
INSTALL_DIR="$WORK_DIR/install"
TOOLCHAIN_FILE="$WORK_DIR/loongarch64.toolchain.cmake"
OPENCV_VERSION="4.10.0"

# Check for dependencies
if ! command -v cmake &> /dev/null; then
    echo "CMake not found. Please install it."
    exit 1
fi

# Download OpenCV if not exists
if [ ! -d "$SRC_DIR" ]; then
    echo "Downloading OpenCV $OPENCV_VERSION..."
    wget -O opencv.zip "https://github.com/opencv/opencv/archive/refs/tags/$OPENCV_VERSION.zip"
    unzip opencv.zip
    mv "opencv-$OPENCV_VERSION" "$SRC_DIR"
    rm opencv.zip
else
    echo "OpenCV source already exists."
fi

# Configure build
echo "Configuring build..."
rm -rf "$BUILD_DIR"
cmake -S "$SRC_DIR" -B "$BUILD_DIR" \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_FILE" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$INSTALL_DIR" \
    -DCPU_BASELINE="" \
    -DBUILD_SHARED_LIBS=ON \
    -DBUILD_TESTS=OFF \
    -DBUILD_PERF_TESTS=OFF \
    -DBUILD_EXAMPLES=OFF \
    -DBUILD_DOCS=OFF \
    -DBUILD_JAVA=OFF \
    -DBUILD_PYTHON3=OFF \
    -DWITH_GTK=OFF \
    -DWITH_QT=OFF \
    -DWITH_FFMPEG=OFF \
    -DWITH_GSTREAMER=OFF \
    -DWITH_1394=OFF \
    -DWITH_V4L=ON \
    -DWITH_CUDA=OFF \
    -DWITH_OPENCL=OFF \
    -DBUILD_ZLIB=ON \
    -DBUILD_JPEG=ON \
    -DBUILD_PNG=ON \
    -DBUILD_TIFF=OFF \
    -DBUILD_WEBP=OFF \
    -DBUILD_OPENEXR=OFF

# Build
echo "Building..."
cmake --build "$BUILD_DIR" -j$(nproc)

# Install
echo "Installing to $INSTALL_DIR..."
cmake --install "$BUILD_DIR"

# Package
echo "Packaging..."
cd "$INSTALL_DIR"
tar -czf "$WORK_DIR/opencv-loongarch64.tar.gz" *
cd "$WORK_DIR"

echo "Build complete! Package created at $WORK_DIR/opencv-loongarch64.tar.gz"
