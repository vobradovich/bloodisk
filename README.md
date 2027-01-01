<p align="center"><img src="assets/icon/icon-256.png" width="128" alt="Bloodisk logo"></p>

# Bloodisk

The disk analyzer and duplicate finder, ported from the Rust app [SquirrelDisk](https://github.com/adileo/squirreldisk) by Adileo Barone to [Blood](https://github.com/anomalyco/blood) 0.0.30. macOS 15 or later on Apple silicon. It only reads: nothing in here deletes or changes your files.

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
blood test
```

| Folder | What is in it |
|---|---|
| `core/` | the tree, the macOS system calls, the parallel scanner, the link between scans and window |
| `chart/` | themes, sunburst and treemap: layout, animation, hit testing |
| `dupes/` | the duplicate finder: comparing, rules, previews |
| `clean/` | "Free up space": the rules for what can be made again, and the search for it in a scanned tree |
| `app/` | state and messages, drawing, the window loop; `pen.blood` paints at exact places |
| `assets/` | typefaces and translations from the original, and the icon: `tools/make_icon.sh` makes it from `icon.svg` |
| `tools/` | `gen_i18n.py` picks the translations from `assets/i18n`; `shot.blood` draws the app offscreen into an image |

Not ported: deleting and the collector, live watching, packaging, removing duplicates, stripes in the chart for what can be cleaned, servers over SSH, cloud storage, sound and shader effects, and answering `scan` from the open app.

Without Full Disk Access the app explains how to give it before each scan, as the original does. macOS gives it to the app a program was started from: for one started in a terminal, that is the terminal. `build/Bloodisk.app`, opened from the Finder, has its own; as it is signed ad hoc, it has to be added again after every build.

Settings go to `~/Library/Application Support/Bloodisk/settings.json`; the original's are left alone.

The typefaces are read from `assets/fonts` when the program runs. A copy elsewhere needs them in a `fonts` folder beside it, or it uses a system font.

"Exact comparison" is off at first, as in the original: files over 4 MB are then compared by samples, so two that differ in a few bytes can show up as copies.

"Free up space" lists caches, logs, crash reports, build folders, AI models and the Trash, by size and by how long they were left unchanged. It only lists them. A folder such as `target` or `node_modules` counts only in the home folder or on another disk, and only beside the file that brings it back. "Check first" marks what may hold something you want.

How this version compares with the Rust one: [ARCHITECTURE.md](ARCHITECTURE.md).

## Original and license

This is an unofficial port of [adileo/squirreldisk](https://github.com/adileo/squirreldisk), based on version 2.7.0 and rewritten in Blood in December 2026. The design, the algorithms, the ring in the icon and most translations come from there. Some of the cleanup rules, and showing what brings a folder back, come from [Leech](https://github.com/cyriltovena/leech) by Cyril Tovena (MIT). Please report problems with this port here, not to the original project.

Licensed under [AGPL-3.0-only](LICENSE), like the original. The typefaces, Inter and Fredoka, are under the SIL Open Font License; their licenses are in `assets/fonts`.
