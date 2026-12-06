#!/bin/sh
set -eu

if [ "$#" -ne 2 ]; then
    printf 'Usage: sh build-media.sh SOURCE_ARCHIVES OUTPUT_DIRECTORY\n' >&2
    exit 2
fi

archives=$(CDPATH= cd -- "$1" && pwd -P)
mkdir -p "$2"
out=$(CDPATH= cd -- "$2" && pwd -P)
sources="$out/sources"
media="$out/media"
mkdir -p "$sources"

export CC=/usr/bin/clang CXX=/usr/bin/clang++ MACOSX_DEPLOYMENT_TARGET=14.0

tar -xf "$archives/ffmpeg-8.1.4.tar.xz" -C "$sources"
cd "$sources/ffmpeg-8.1.4"
./configure --prefix="$media" --install-name-dir=@rpath --cc="$CC" \
    --disable-autodetect --disable-everything --disable-programs --disable-doc \
    --disable-avdevice --disable-static --enable-shared --disable-x86asm \
    --enable-demuxer=mov --enable-decoder=h264,aac --enable-parser=h264,aac \
    --enable-bsf=h264_mp4toannexb,aac_adtstoasc
make -j"${JOBS:-8}"
make install

tar -xf "$archives/gstreamer-monorepo-1.28.9.tar.gz" -C "$sources"
gst="$sources/gstreamer-1.28.9"
if [ -d "$archives/gstreamer-wraps" ]; then
    mkdir -p "$gst/subprojects/packagecache"
    cp -R "$archives/gstreamer-wraps/." "$gst/subprojects/packagecache/"
fi
export PKG_CONFIG=pkgconf PKG_CONFIG_LIBDIR="$media/lib/pkgconfig" PKG_CONFIG_PATH=
export LDFLAGS="-Wl,-headerpad_max_install_names"

meson setup "$out/gstreamer-build" "$gst" --prefix="$media" --libdir=lib --buildtype=release \
    -Dauto_features=disabled -Dbuild-tools-source=system -Dtools=enabled -Dugly=disabled -Dlibav=enabled \
    -Dgstreamer:check=enabled \
    -Dgst-plugins-base:gl=enabled -Dgst-plugins-base:gl_api=opengl \
    -Dgst-plugins-base:gl_platform=cgl -Dgst-plugins-base:gl_winsys=cocoa \
    -Dgst-plugins-base:app=enabled -Dgst-plugins-base:audioconvert=enabled \
    -Dgst-plugins-base:audioresample=enabled -Dgst-plugins-base:playback=enabled \
    -Dgst-plugins-base:typefind=enabled -Dgst-plugins-base:videoconvertscale=enabled \
    -Dgst-plugins-good:audioparsers=enabled -Dgst-plugins-good:isomp4=enabled \
    -Dgst-plugins-good:deinterlace=enabled -Dgst-plugins-good:videofilter=enabled \
    -Dgst-plugins-bad:audiobuffersplit=enabled -Dgst-plugins-bad:videoparsers=enabled
meson compile -C "$out/gstreamer-build" -j "${JOBS:-8}"
meson install -C "$out/gstreamer-build" --no-rebuild
