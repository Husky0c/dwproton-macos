# Third-party components

The port is based on Wine and Dawn Winery's Wine fork. The Wine project contributors are listed in the AUTHORS file. Wine and the macOS changes are licensed under the LGPL 2.1 or later. The shared-surface adaptation draws from CodeWeavers' published CrossOver 26.3.0 Wine source. [Wine](https://www.winehq.org/) · [Dawn Winery Wine](https://dawn.wine/dawn-winery/wine-dwproton) · [Contributors](AUTHORS) · [Wine license](COPYING.LIB) · [CodeWeavers source downloads](https://www.codeweavers.com/crossover/source)

The macOS MSync backend is adapted from the LGPL Wine source shipped with CrossOver 26.3.0. It builds on Marc-Aurel Zent's Wine MSync implementation and Zebediah Figura's synchronization work. [CodeWeavers source archive](https://media.codeweavers.com/pub/crossover/source/crossover-sources-26.3.0.tar.gz) · [Wine MSync](https://github.com/marzent/wine-msync)

The binary distribution contains these runtime libraries. The source archive contains the corresponding source releases and their original licensing notices.

| Library | Version | Upstream |
| --- | --- | --- |
| FreeType | 2.15.0 | [FreeType](https://freetype.org/) |
| GMP | 6.3.0 | [GNU MP](https://gmplib.org/) |
| Nettle and Hogweed | 4.0 | [Nettle](https://www.lysator.liu.se/~nisse/nettle/) |
| libtasn1 | 4.21.0 | [GNU libtasn1](https://www.gnu.org/software/libtasn1/) |
| GnuTLS | 3.8.14 | [GnuTLS](https://www.gnutls.org/) |
