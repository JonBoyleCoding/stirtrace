#!/usr/bin/env bash
# Build and install the shared-library OpenCV 2.4 that stirtrace links against, without Python or GUI backends.
# Usage: build-opencv2-linux.sh <opencv version> <install prefix>
set -euo pipefail

if [ $# -ne 2 ]; then
  echo "usage: build-opencv2-linux.sh <opencv version> <install prefix>" >&2
  exit 2
fi

opencv_version="$1"
install_prefix="$2"
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

# Download OpenCV source
curl -fsSLo "$work_dir/opencv.tar.gz" "https://github.com/opencv/opencv/archive/refs/tags/${opencv_version}.tar.gz"

# Extract OpenCV source
mkdir "$work_dir/source"
tar -xzf "$work_dir/opencv.tar.gz" -C "$work_dir/source" --strip-components=1

# Configure OpenCV
cmake -S "$work_dir/source" -B "$work_dir/build" -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX="$install_prefix" \
  -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
  -DBUILD_SHARED_LIBS=ON \
  -DBUILD_TESTS=OFF \
  -DBUILD_PERF_TESTS=OFF \
  -DBUILD_DOCS=OFF \
  -DBUILD_EXAMPLES=OFF \
  -DBUILD_opencv_python=OFF \
  -DBUILD_opencv_java=OFF \
  -DBUILD_opencv_nonfree=OFF \
  -DBUILD_opencv_ts=OFF \
  -DENABLE_PRECOMPILED_HEADERS=OFF \
  -DWITH_CUDA=OFF \
  -DWITH_FFMPEG=OFF \
  -DWITH_GSTREAMER=OFF \
  -DWITH_GTK=OFF \
  -DWITH_OPENEXR=OFF \
  -DWITH_OPENCL=OFF \
  -DWITH_IPP=OFF \
  -DWITH_TBB=OFF \
  -DWITH_1394=OFF \
  -DWITH_V4L=OFF

# Build OpenCV
cmake --build "$work_dir/build" --parallel

# Install OpenCV
cmake --install "$work_dir/build"
