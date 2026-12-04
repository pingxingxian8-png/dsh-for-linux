# Changelog

## 0.2.3-alpha.3-linux.1 — 2026-12-03

Linux port rebased on upstream `0.2.3-alpha.3` (previously `0.2.3-alpha.1`).

### Upstream features now included
- Voice input via DeepSeek cloud speech recognition
- Experimental voice reading plugin (TTS) for assistant replies
- Vendor upgrades (cordis 4.2.0-alpha.2 and related packages)
- Node.js runtime requirement raised to 24.22.3

### Packaging fixes
- Add AppStream metainfo (`/usr/share/metainfo/…metainfo.xml`), standard hicolor icon
  sizes (16–512) and `<pkgname>`, so the app shows up in Plasma Discover / GNOME Software
- Launch flag `--in-process-gpu` added next to `--disable-gpu`: the separate GPU process
  could fail to start and take the whole app down with a fatal error

### Port changes
- Patch rebased onto the current master (40 files, +479/−54); only one trivial conflict
  (`apps/desktop/package.json` homepage field) had to be re-applied by hand
- Bundled `dsh-aria2-download` plugin now ships an English `USAGE.md` and neutral author metadata
- Portable helper scripts keep English filenames
- Runtime downloads during the build tolerate broken certificate chains (checksums still verified)

## 0.2.3-alpha.1-linux.1 — 2026-11-23

Linux port of the DSH desktop shell, based on upstream `0.2.3-alpha.1`.

### Added
- Linux x86_64 desktop build: `.deb` package and a portable tarball
- electron-builder `linux` target (deb) with maintainer metadata and icon
- Portable helper scripts (English filenames, bilingual docs): `start.sh`,
  `install-shortcuts.sh`, `uninstall-shortcuts.sh`, `check-dependencies.sh`, `COMPATIBILITY.txt`
- Bundled `dsh-aria2-download` plugin (no dependencies, disabled by default, English `USAGE.md`)
- Privacy scrubbing of build artifacts: build-machine paths removed, Python bytecode caches deleted

### Adaptation
- Packaging target allow-list and host guards accept `linux-x64`
- Runtime preparation (Electron / Node / Python) resolves paths for the target platform
- pnpm 11 argument-parsing differences handled (direct tsx invocation, serial packing)
- `linux-x64` allowed in release and update target enums

### Desktop experience
- App named "DSH for Linux" (window title, sidebar, 8 locales)
- Menu bar hidden by default (`Alt` reveals it)
- Linux system tray; closing the window hides it, tray icon or a second launch brings it back
- Official whale window icon; the yellow variant is used only for the desktop shortcut
- Localized context menu (Undo/Redo/Cut/Copy/Paste/Select All)

### Input method and system integration
- Launch arguments `--ozone-platform=x11 --disable-gpu`: fcitx5 works through XIM, and the GPU
  process crash under XWayland is avoided
- Immediate exit on `SIGTERM`; KDE `isShuttingDown` is checked before hiding a window, so the
  session manager never waits for the countdown
- Single-instance lock: a repeated launch focuses the existing window

### Known issues
- x86_64 only, unsigned, no auto-update
- Requires GTK3/NSS/ALSA and the usual Electron libraries (see Compatibility)
