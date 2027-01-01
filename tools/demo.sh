#!/usr/bin/env bash
# Makes a folder FOLDER with sample files and draws the screens of it to build/screens, with build/shot.
set -euo pipefail
cd "$(dirname "$0")/.."
D="${1:?a folder to make}"
if [ -e "$D" ]; then echo "$D is there already" >&2; exit 1; fi
put() { mkdir -p "$D/$(dirname "$1")" && head -c "$2" /dev/urandom > "$D/$1"; }
put Movies/holiday.mp4 9000000
put Movies/birthday.mp4 5000000
put Music/song.flac 3000000
put Projects/app/target/debug/app 4000000
echo > "$D/Projects/app/Cargo.toml"
put Projects/site/node_modules/lib/index.js 2000000
echo {} > "$D/Projects/site/package.json"
mkdir -p "$D/Pictures" "$D/Backup"
cp screenshots/treemap.png "$D/Pictures/chart.png"
cp screenshots/treemap.png "$D/Backup/chart (1).png"
cp "$D/Music/song.flac" "$D/Backup/"
mkdir -p build/screens
# preferences of its own: drawing must not change anybody's
export BLOODISK_CONFIG_DIR="$D/.demo"
draw() { local out="$1"; shift; timeout 60 build/shot "$1" "build/screens/$out.ppm" "${@:2}"; }
draw home -
draw sunburst "$D"
draw treemap "$D" treemap menu 300 200
draw settings - settings
draw duplicates - dupes place "$D/Pictures" place "$D/Backup" place "$D/Music" compare down open
# what is in a project counts in the home folder only
case "$(uname)" in MINGW* | MSYS*) export USERPROFILE="$(cygpath -w "$D")" ;; *) export HOME="$D" ;; esac
draw clean "$D" clean
