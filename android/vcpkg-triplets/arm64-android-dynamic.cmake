# Overlay triplet for the handful of libraries this engine only ever
# dlopen()'s at runtime (image_png.c, libcurl.c -- neither has a
# LINK_TO_* static-link escape hatch, unlike jpeg/vorbis/freetype/zlib).
# Those need a real standalone .so bundled into the APK; everything else
# uses the plain arm64-android (static) triplet instead.
set(VCPKG_TARGET_ARCHITECTURE arm64)
set(VCPKG_CRT_LINKAGE dynamic)
set(VCPKG_LIBRARY_LINKAGE dynamic)
set(VCPKG_CMAKE_SYSTEM_NAME Android)
set(VCPKG_CMAKE_SYSTEM_VERSION 28)
set(VCPKG_MAKE_BUILD_TRIPLET "--host=aarch64-linux-android")
set(VCPKG_CMAKE_CONFIGURE_OPTIONS -DANDROID_ABI=arm64-v8a)
