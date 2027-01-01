<p align="center"><img src="assets/icon/icon-256.png" width="128" alt="Bloodisk logo"></p>

# Bloodisk

The disk analyzer and duplicate finder, ported from the Rust app [SquirrelDisk](https://github.com/adileo/squirreldisk) by Adileo Barone to [Blood](https://github.com/anomalyco/blood) 0.0.30. For macOS 15 or later on Apple silicon; as a [preview](#linux-and-windows) also for Linux and Windows. It only reads: nothing in here deletes or changes your files.

![A folder as a sunburst: each ring is one level deeper](screenshots/sunburst.png)

| Treemap | Duplicate finder |
|---|---|
| ![The same folder as a treemap](screenshots/treemap.png) | ![Sets of identical files, with a preview and where each copy is](screenshots/duplicates.png) |

![Free up space: caches, logs and build folders, with the command that brings each back](screenshots/cleanup.png)

```sh
blood build bloodisk.main -o build/bloodisk
build/bloodisk                        # the app
build/bloodisk ~/Downloads            # the app, scanning a folder
build/bloodisk scan . -d 2 --json     # in the terminal
tools/make_app.sh                     # build/Bloodisk.app, for this Mac
tools/make_linux.sh                   # build/bloodisk-…-linux-….tar.gz, on Linux
tools/make_windows.ps1                # build/bloodisk-…-windows-x64.zip, on Windows
blood test
```

| Folder | What is in it |
|---|---|
| `core/` | the tree, the system calls (`platform_mac`, `platform_linux`, `platform_windows`), the parallel scanner, the link between scans and window |
| `chart/` | themes, sunburst and treemap: layout, animation, hit testing |
| `dupes/` | the duplicate finder: comparing, rules, previews |
| `clean/` | "Free up space": the rules for what can be made again, and the search for it in a scanned tree |
| `app/` | state and messages, drawing, the window loop; `pen.blood` paints at exact places |
| `assets/` | typefaces and translations from the original, and the icon: `tools/make_icon.sh` makes it from `icon.svg` |
| `tools/` | `gen_i18n.py` picks the translations from `assets/i18n`; `shot.blood` draws the app offscreen into an image |

## Linux and Windows

These are a preview: every change is tested on both by [GitHub Actions](.github/workflows/build.yml), which also makes the downloads, but hardly anybody has used them on a real desktop yet.

- **Linux**, x86-64 or ARM: Ubuntu 24.04 or as new, with a Vulkan driver. Unpack the archive and run `./bloodisk`. To choose a folder it needs `zenity` or `kdialog`.
- **Windows 10 or 11**, x64: unpack the ZIP and open `Bloodisk.exe`. It isn't signed, so Windows may warn. `bloodisk-cli.exe` is the same program for the terminal.
- On x86-64 both need a processor with AVX2 (x86-64-v3): Intel Haswell, AMD Zen or newer.

What is different there: pictures of files only for common image formats, not for HEIC or videos; no rotation as the camera noted it; and files that share their blocks on Btrfs or XFS count in full, as do small files with several names on Windows. On GNOME the app uses X11, as windows made with Blood have [no title bar](https://github.com/anomalyco/blood/issues/13425) on Wayland there.

To build it: on Linux Clang 19 or newer and [wgpu-native](https://github.com/gfx-rs/wgpu-native) v29, on Windows LLVM and the Visual Studio Build Tools. The workflow shows every step.

## More about it

Not ported: deleting and the collector, live watching, installers, removing duplicates, stripes in the chart for what can be cleaned, servers over SSH, cloud storage, sound and shader effects, and answering `scan` from the open app.

On a Mac without Full Disk Access the app explains how to give it before each scan, as the original does. macOS gives it to the app a program was started from: for one started in a terminal, that is the terminal. `build/Bloodisk.app`, opened from the Finder, has its own; as it is signed ad hoc, it has to be added again after every build.

Settings go to `settings.json` in `~/Library/Application Support/Bloodisk`, `~/.config/bloodisk` or `%APPDATA%\Bloodisk`; the original's are left alone.

The typefaces are read from `assets/fonts` when the program runs. A copy elsewhere needs them in a `fonts` folder beside it, or it uses a system font.

"Exact comparison" is off at first, as in the original: files over 4 MB are then compared by samples, so two that differ in a few bytes can show up as copies.

"Free up space" lists caches, logs, crash reports, build folders, AI models and the Trash, by size and by how long they were left unchanged. It only lists them. A folder such as `target` or `node_modules` counts only in the home folder or on another disk, and only beside the file that brings it back. "Check first" marks what may hold something you want.

How this version compares with the Rust one: [ARCHITECTURE.md](ARCHITECTURE.md).

## Original and license

This is an unofficial port of [adileo/squirreldisk](https://github.com/adileo/squirreldisk), based on version 2.7.0 and rewritten in Blood in December 2026. The design, the algorithms, the ring in the icon and most translations come from there. Some of the cleanup rules, and showing what brings a folder back, come from [Leech](https://github.com/cyriltovena/leech) by Cyril Tovena (MIT). Please report problems with this port here, not to the original project.

Licensed under [AGPL-3.0-only](LICENSE), like the original. The typefaces, Inter and Fredoka, are under the SIL Open Font License; their licenses are in `assets/fonts`.
