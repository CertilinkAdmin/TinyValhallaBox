#!/bin/bash

# Setup Godot 4.3 for CI/CD builds
set -e

GODOT_VERSION="4.3"
GODOT_URL="https://downloads.tuxfamily.org/godotengine/${GODOT_VERSION}"

echo "Setting up Godot ${GODOT_VERSION} for CI/CD..."

# Download Godot for Linux
if [[ "$RUNNER_OS" == "Linux" ]]; then
    echo "Downloading Godot for Linux..."
    wget -q "${GODOT_URL}/Godot_v${GODOT_VERSION}-stable_linux_headless.64.zip"
    unzip -q "Godot_v${GODOT_VERSION}-stable_linux_headless.64.zip"
    mv Godot_v${GODOT_VERSION}-stable_linux_headless.64 godot
    chmod +x godot/godot
    
    # Upload as artifact for other jobs
    echo "Uploading Godot Linux artifact..."
    # This will be handled by the workflow
fi

# Download Godot for Windows
if [[ "$RUNNER_OS" == "Windows" ]]; then
    echo "Downloading Godot for Windows..."
    curl -L -o "Godot_v${GODOT_VERSION}-stable_win64_headless.zip" "${GODOT_URL}/Godot_v${GODOT_VERSION}-stable_win64_headless.zip"
    unzip -q "Godot_v${GODOT_VERSION}-stable_win64_headless.zip"
    mv Godot_v${GODOT_VERSION}-stable_win64_headless godot
    
    # Upload as artifact for other jobs
    echo "Uploading Godot Windows artifact..."
    # This will be handled by the workflow
fi

echo "Godot setup complete!"
