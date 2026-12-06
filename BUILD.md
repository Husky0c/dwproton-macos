# Build on Intel macOS

This repository contains the Wine source tree and macOS changes. The upstream base is Dawn Winery Wine commit `a45ed99f3b9898eaec1303458bf40d082a6565b7`. [Upstream Wine commit](https://dawn.wine/dawn-winery/wine-dwproton/commit/a45ed99f3b9898eaec1303458bf40d082a6565b7)

Install the Xcode Command Line Tools, GNU Autoconf, M4, Bison 3, pkgconf, Python 3, Meson and Ninja. Put them on `PATH`. The release was compiled with the `llvm-mingw-20261117-ucrt-macos-universal` toolchain. [LLVM-MinGW release](https://github.com/mstorsjo/llvm-mingw/releases/tag/20261117)

Clone the repository and run the following from its root. Set `LLVM_MINGW` to the toolchain directory and `DEPENDENCY_ARCHIVES` to the dependency archive directory. The corresponding release source archive includes the sources under `dependencies/` and the Meson downloads under `dependencies/gstreamer-wraps/`. [Dependency versions](THIRD_PARTY.md) · [Release source archives](https://github.com/Husky0c/dwproton-macos/releases)

```sh
sh build-deps.sh "$DEPENDENCY_ARCHIVES" "$PWD/out/deps"
sh build.sh "$LLVM_MINGW" "$PWD/out/deps/freetype" "$PWD/out/deps/tls" "$PWD/out/wine-build"
sh package-macos.sh "$PWD/out/wine-build/stage/opt/dwproton-macos" "$PWD/out/deps/sources" "$PWD/out"
```

`build.sh` generates the Wine configure script and builds the checked-out source in the output directory you supply. Use a new output directory for each build. `JOBS` sets the compilation parallelism and defaults to eight. The installed Wine runtime is in `out/wine-build/stage/opt/dwproton-macos` and can be moved as a directory. When a Windows application requests Vulkan, Wine uses the installed 1401 NVIDIA Vulkan runtime.

`build-deps.sh` places the FFmpeg and GStreamer libraries in `out/deps/media`. `build.sh` bundles them with Wine. Set `MEDIA_PREFIX` when you build the dependencies in a separate directory.

`package-macos.sh` reads the macOS release version from `MACOS_VERSION` and generates `out/dwproton-x64-macos-11.0.5.app` for Heroic. The Wine CLI reports the Git build identifier when built from a tagged checkout.
