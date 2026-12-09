#!/usr/bin/env bash
# Build and install static-library OpenCV 2.4 for macOS arm64, with its image codecs built in and no Python or video backends.
# Usage: build-static-opencv2-macos.sh <opencv version> <install prefix>
set -euo pipefail

if [ $# -ne 2 ]; then
  echo "usage: build-static-opencv2-macos.sh <opencv version> <install prefix>" >&2
  exit 2
fi

opencv_version="$1"
install_prefix="$2"
patch_file="$(cd "$(dirname "$0")/../patches" && pwd)/opencv2-macos.patch"
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

# Download OpenCV source
curl -fsSLo "$work_dir/opencv.tar.gz" "https://github.com/opencv/opencv/archive/refs/tags/${opencv_version}.tar.gz"

# Extract OpenCV source
mkdir "$work_dir/source"
tar -xzf "$work_dir/opencv.tar.gz" -C "$work_dir/source" --strip-components=1

# Patch the bundled zlib and libpng
patch -p1 -d "$work_dir/source" < "$patch_file"

# Configure OpenCV
cmake -S "$work_dir/source" -B "$work_dir/build" -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX="$install_prefix" \
  -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
  -DCMAKE_CXX_STANDARD=11 \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_OSX_DEPLOYMENT_TARGET=12.0 \
  -DBUILD_SHARED_LIBS=OFF \
  -DBUILD_ZLIB=ON \
  -DBUILD_PNG=ON \
  -DBUILD_JPEG=ON \
  -DBUILD_TIFF=ON \
  -DBUILD_TESTS=OFF \
  -DBUILD_PERF_TESTS=OFF \
  -DBUILD_DOCS=OFF \
  -DBUILD_EXAMPLES=OFF \
  -DBUILD_opencv_python=OFF \
  -DBUILD_opencv_java=OFF \
  -DBUILD_opencv_nonfree=OFF \
  -DBUILD_opencv_ts=OFF \
  -DENABLE_PRECOMPILED_HEADERS=OFF \
  -DENABLE_SSE=OFF \
  -DENABLE_SSE2=OFF \
  -DENABLE_SSE3=OFF \
  -DENABLE_SSSE3=OFF \
  -DENABLE_SSE41=OFF \
  -DENABLE_SSE42=OFF \
  -DENABLE_AVX=OFF \
  -DWITH_FFMPEG=OFF \
  -DWITH_QTKIT=OFF \
  -DWITH_AVFOUNDATION=OFF \
  -DWITH_QUICKTIME=OFF \
  -DWITH_JASPER=OFF \
  -DWITH_OPENEXR=OFF \
  -DWITH_OPENCL=OFF \
  -DWITH_TBB=OFF

# Build OpenCV
cmake --build "$work_dir/build" --parallel

# Install OpenCV
cmake --install "$work_dir/build"
