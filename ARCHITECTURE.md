# SquirrelDisk in Rust, Bloodisk in Blood

The core is the same program: scanning, the file tree and both charts use the same algorithms in both versions. The window code and the background work are built differently.

## Architecture

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/architecture-dark.svg">
  <img src="assets/architecture-light.svg" alt="Rust: one App object draws, reads the mouse and changes state; it shares sessions and threads through locks, over local, SSH, cloud and demo sources. Blood: draw(state) only reads the state and update(state, message) is the one place that changes it; commands go down to one tree and three services over local files, and results come back on a timer.">
</picture>

## Modules by size

Lines of code, without blank lines, comments and tests. Same: same algorithm. Close: same behaviour, written differently.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/modules-dark.svg">
  <img src="assets/modules-light.svg" alt="Bar chart: lines of code per module in Rust and Blood, and how similar the two are">
</picture>

The chart leaves out “Free up space” and the Linux and Windows preview, which came later. In these areas Rust has 11,253 lines and Blood 5,015. Most of the gap is work Blood does not do: no SSH or cloud, one scan at a time, and no collecting or deleting of duplicates.

Another 5,137 lines are for features only Rust has, such as cloud storage, SSH, cleanup, deleting and live watching.

## Where they really differ

| Area | Rust | Blood |
|---|---|---|
| **Mouse and clicks** | Handled while drawing | Drawing only creates messages; one `update` function handles them |
| **Background work** | Threads and shared data in many files | Three services that finish before the app closes |
| **Comparing duplicates** | Starts while files are still being listed | Lists everything first, then checks the biggest savings first |
| **Remembered fingerprints** | Kept on disk | Lost when you quit |
| **Chart drawing** | Custom shader | Plain triangles |
| **Libraries** | 18 direct, 377 packages in the lock file | 5 direct, 13 in total, all Blood’s own |
| **Tests** | 58 | 69 |
| **App binary** | 8.5 MB | 3.9 MB |

## Features missing in Blood

| Feature | What Rust has | Blood |
|---|---|---|
| **Deleting** | Move to Trash, delete for good, secure erase, copy elsewhere first, the collector, and protection for system folders. Removing duplicates is part of this | Left out on purpose |
| **Live updates** | The chart follows changes on the disk by itself | Left out on purpose |
| **Windows and Linux** | Both systems, plus installers, a signed and notarized Mac app, and portable mode | A preview of both, as archives to unpack |
| **Free up space** | Finds caches, logs and leftovers, deletes them, and marks them with stripes in the chart | Lists them, with filters by size and age that Rust does not have. No deleting, on purpose; no stripes yet |
| **Servers and cloud** | Scans over SSH, and 70+ storage services through rclone | Not ported yet |
| **Several scans** | Keeps several scans open and lists recent ones on the home screen | Not ported yet |
| **System integration** | “Scan with” in the Finder menu, setting up the terminal command, dropping a folder on the window, scan progress in the Dock icon | Not ported yet |
| **Terminal** | The open app answers `scan` at once from a scan it already has | Not ported yet |
| **Small things** | Sounds, shader effects, window sized to the screen, a demo disk | Not ported yet |

## Bugs found in the Rust version

| Where | Rust | Blood |
|---|---|---|
| **Large duplicates** | Compared by samples unless exact comparison is on, so files that differ in a few bytes can be moved to the Trash as copies | Same samples, but it cannot delete |
| **Shared files (links, clones)** | Counted twice after a rescan, when a folder is expanded, or during live updates | Fixed |
| **Patterns in keep rules** | A pattern with many `*` can freeze the app | Fixed |
| **Photo and video details (macOS)** | Size, date and camera get mixed up, because macOS returns them in a different order | Fixed |
| **Remembered fingerprints** | Matched by size and modified date, so an edit that keeps both goes unnoticed | Fixed |

## Which design is better

Blood’s is easier to test, because every change goes through one function. Rust’s does more and has been used in real releases.

The fixes above are worth taking back to Rust, starting with comparing whole files before deleting duplicates.
