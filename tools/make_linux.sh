#!/usr/bin/env bash
# Builds the program on Linux and puts it, with what it needs, in build/bloodisk-VERSION-linux-ARCH.tar.gz.
#
# Needs Blood, Clang 19 or newer, lld, the development packages of Wayland, XCB, xkbcommon, FreeType,
# HarfBuzz, Fontconfig and D-Bus, and in WGPU an unpacked wgpu-native v29.
# With `--test` it checks and tests first.
set -euo pipefail
cd "$(dirname "$0")/.."
WGPU="$(realpath "${WGPU:?set WGPU to an unpacked wgpu-native v29}")"
CLANG="$(command -v "${CLANG:-clang}")"
VERSION="$(sed -n 's/^pub const VERSION: str = "\(.*\)"$/\1/p' cli.blood)"
NAME="bloodisk-$VERSION-linux-$(uname -m | sed 's/aarch64/arm64/')"
# Blood takes headers only from beside its compiler, so Clang is called through this. The program
# finds the library in `lib` beside itself.
mkdir -p "$WGPU/bin" build
cat > "$WGPU/bin/clang" <<WRAP
#!/bin/sh
exec "$CLANG" -DUI_LINUX_HAS_WGPU=1 -I"$WGPU/include" -L"$WGPU/lib" -Wl,-rpath,'\$ORIGIN/lib' "\$@"
WRAP
chmod +x "$WGPU/bin/clang"
export BLOOD_CC="$WGPU/bin/clang"
export LD_LIBRARY_PATH="$WGPU/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
if [ "${1:-}" = --test ]; then
    blood check
    blood lint
    blood test
fi
blood build bloodisk.main -o build/bloodisk
OUT="build/$NAME"
rm -rf "$OUT"
mkdir -p "$OUT/lib" "$OUT/fonts"
cp build/bloodisk "$OUT/"
cp "$WGPU/lib/libwgpu_native.so" "$OUT/lib/"
cp assets/fonts/* "$OUT/fonts/"
cp assets/icon/icon-256.png "$OUT/bloodisk.png"
cp LICENSE "$OUT/"
# the terms of what is in the program, where they are at hand
BLOOD_DIR="$(dirname "$(realpath "$(command -v blood)")")"
for f in LICENSE THIRD-PARTY-NOTICES.md UNICODE-LICENSE.txt; do if [ -f "$BLOOD_DIR/$f" ]; then cp "$BLOOD_DIR/$f" "$OUT/Blood-$f"; fi; done
for f in LICENSE.MIT LICENSE.APACHE; do if [ -f "$WGPU/$f" ]; then cp "$WGPU/$f" "$OUT/lib/wgpu-native-$f"; fi; done
tar czf "$OUT.tar.gz" -C build "$NAME"
echo "$PWD/$OUT.tar.gz"
