#!/bin/bash

# Configuration
TARGET_USER="root"
DEFAULT_IP="192.168.214.82"
TARGET_DIR="/root/opencv_test"
PACKAGE="opencv-loongarch64.tar.gz"
TEST_APP="test_opencv_app"
SSH_OPTIONS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"

# Determine script directory
SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

# Get IP from argument or prompt
if [ -n "$1" ]; then
    TARGET_IP="$1"
else
    read -p "Enter target Board IP [$DEFAULT_IP]: " input_ip
    TARGET_IP="${input_ip:-$DEFAULT_IP}"
fi

echo "Deploying to $TARGET_USER@$TARGET_IP..."

# Create directory on target
ssh $SSH_OPTIONS "$TARGET_USER@$TARGET_IP" "mkdir -p $TARGET_DIR"

# Copy OpenCV package
echo "Copying OpenCV libraries..."
scp $SSH_OPTIONS "$SCRIPT_DIR/$PACKAGE" "$TARGET_USER@$TARGET_IP:$TARGET_DIR/"

# Copy Test App
echo "Copying Test Application..."
scp $SSH_OPTIONS "$SCRIPT_DIR/$TEST_APP" "$TARGET_USER@$TARGET_IP:$TARGET_DIR/"

# Install and Run on target
echo "Installing and Running on target..."
ssh $SSH_OPTIONS "$TARGET_USER@$TARGET_IP" "
    cd $TARGET_DIR
    
    # Extract libraries (BusyBox tar doesn't support --strip-components)
    mkdir -p lib
    # Extract to a temp dir first then move
    mkdir -p temp_extract
    tar -xzf $PACKAGE -C temp_extract
    cp -rf temp_extract/* lib/
    rm -rf temp_extract
    
    # Move libraries to a clean location or set LD_LIBRARY_PATH
    # The structure inside tar is usually install/lib or just lib depending on how it was packed
    # Let's find where the .so files are
    LIB_PATH=\$(find lib -name "libopencv_core.so*" | head -n 1 | xargs dirname)
    
    if [ -z "\$LIB_PATH" ]; then
        echo "Error: Could not find OpenCV libraries in extracted package."
        find lib
        exit 1
    fi
    
    export LD_LIBRARY_PATH=$TARGET_DIR/\$LIB_PATH:\$LD_LIBRARY_PATH
    echo "LD_LIBRARY_PATH set to: \$LD_LIBRARY_PATH"
    
    echo 'Running test application...'
    chmod +x $TEST_APP
    ./$TEST_APP
    
    if [ -f test_output.jpg ]; then
        echo 'Verification Successful: test_output.jpg generated.'
    else
        echo 'Verification Failed: Output image not found.'
    fi
"

echo "Done."
