#!/usr/bin/env bash
# Build and install static-library Qt 6 base (Core, Gui, Widgets) for macOS arm64, with its third-party libraries built in.
# Usage: build-static-qt-macos.sh <qt version> <install prefix>
set -euo pipefail

if [ $# -ne 2 ]; then
  echo "usage: build-static-qt-macos.sh <qt version> <install prefix>" >&2
  exit 2
fi

qt_version="$1"
install_prefix="$2"
qt_series="${qt_version%.*}"
patch_file="$(cd "$(dirname "$0")/../patches" && pwd)/qtbase-macos.patch"

# Qt refuses a build path with symlinks, and macOS temporary directories are under the /var symlink
work_dir="$(cd "$(mktemp -d)" && pwd -P)"
trap 'rm -rf "$work_dir"' EXIT

# Download Qt source
curl -fsSLo "$work_dir/qtbase.tar.xz" \
  "https://download.qt.io/archive/qt/${qt_series}/${qt_version}/submodules/qtbase-everywhere-src-${qt_version}.tar.xz"

# Extract Qt source
mkdir "$work_dir/source"
tar -xJf "$work_dir/qtbase.tar.xz" -C "$work_dir/source" --strip-components=1

# Patch the bundled libpng
patch -p1 -d "$work_dir/source" < "$patch_file"

# Configure static Qt
cmake -S "$work_dir/source" -B "$work_dir/build" -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX="$install_prefix" \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_OSX_DEPLOYMENT_TARGET=12.0 \
  -DBUILD_SHARED_LIBS=OFF \
  -DQT_BUILD_EXAMPLES=OFF \
  -DQT_BUILD_TESTS=OFF \
  -DFEATURE_dbus=OFF \
  -DFEATURE_openssl=OFF \
  -DFEATURE_sql=OFF \
  -DFEATURE_system_zlib=OFF \
  -DFEATURE_system_png=OFF \
  -DFEATURE_system_jpeg=OFF \
  -DFEATURE_system_freetype=OFF \
  -DFEATURE_system_harfbuzz=OFF \
  -DFEATURE_system_pcre2=OFF \
  -DFEATURE_system_doubleconversion=OFF

# Build Qt
cmake --build "$work_dir/build" --parallel

# Install Qt
cmake --install "$work_dir/build"
