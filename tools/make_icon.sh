#!/usr/bin/env bash
# Writes assets/icon/Bloodisk.icns and icon-256.png from assets/icon/icon.svg.
set -euo pipefail
cd "$(dirname "$0")/../assets/icon"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
draw() { sips -s format png "$1" --out "$T/full.png" >/dev/null; }
draw icon.svg
sips -z 256 256 "$T/full.png" --out icon-256.png >/dev/null
# macOS icons have a clear margin: the square is 824 of 1024 points
sed 's/viewBox="0 0 1024 1024"/viewBox="-124.27 -124.27 1272.54 1272.54" width="1024" height="1024"/' icon.svg > "$T/inset.svg"
draw "$T/inset.svg"
mkdir "$T/Bloodisk.iconset"
for n in 16 32 128 256 512; do
    sips -z $n $n "$T/full.png" --out "$T/Bloodisk.iconset/icon_${n}x$n.png" >/dev/null
    sips -z $((n * 2)) $((n * 2)) "$T/full.png" --out "$T/Bloodisk.iconset/icon_${n}x$n@2x.png" >/dev/null
done
iconutil -c icns "$T/Bloodisk.iconset" -o Bloodisk.icns
# for Windows: a list of sizes, then the pictures as they are
for n in 16 32 48; do sips -z $n $n "$T/full.png" --out "$T/$n.png" >/dev/null; done
python3 - "$T/16.png" "$T/32.png" "$T/48.png" icon-256.png <<'PY'
import struct, sys
pictures = [open(p, "rb").read() for p in sys.argv[1:]]
at = 6 + 16 * len(pictures)
head = struct.pack("<HHH", 0, 1, len(pictures))
for p in pictures:
    w = struct.unpack(">I", p[16:20])[0]
    head += struct.pack("<BBBBHHII", w % 256, w % 256, 0, 0, 1, 32, len(p), at)
    at += len(p)
open("Bloodisk.ico", "wb").write(head + b"".join(pictures))
PY
