# DSH for Linux

**English** | [中文](README.zh.md)

A Linux port of the DeepSeek Harness (DSH) desktop shell.

Upstream DSH ships its desktop app for Windows and macOS only — the packaging target
allow-list in the upstream source contains just `mac-arm64`, `mac-x64` and `win-x64`.
This project adds a Linux target to that Electron shell and ships a `.deb` package and a
portable tarball.

> Unofficial project. Not affiliated with, endorsed by, or supported by DeepSeek.
> The application code comes from [deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness) (MIT);
> this repository only adds Linux packaging and adaptation.

![preview](docs/preview.webp)

## Features

- Native Electron window (not a browser wrapper) with tray icon, single instance, and close-to-tray
- Official whale icon; the yellow variant is used only for the desktop shortcut to mark this as unofficial
- App name "DSH for Linux"; UI follows the system language across 8 built-in locales
- Localized context menu (Undo/Cut/Copy/Paste/Select All)
- Chinese input: the launcher forces XWayland (`--ozone-platform=x11`) with software rendering
  (`--disable-gpu`), so fcitx5 works through XIM and the GPU process no longer crashes
- Logout/shutdown never blocks: `SIGTERM` quits immediately, and an in-progress KDE logout is detected
- Menu bar hidden by default (`Alt` reveals it)
- Bundled `aria2` download plugin at `resources/plugins/dsh-aria2-download` — **disabled by default**,
  with an English `USAGE.md`

## Install

### Debian / Ubuntu (deb)

```bash
sudo dpkg -i deepseek-harness-*.deb
sudo apt-get -f install   # resolve dependencies
```

Rootless, per-user install (unpacks to `~/Applications`, adds a menu entry and a desktop icon):

```bash
bash dsh-install.sh                  # install
bash dsh-install.sh --uninstall      # remove
```

### Portable (no installation)

```bash
tar xzf deepseek-harness-portable-*.tar.gz
cd DSH-for-Linux-Portable
./start.sh                 # launch
./install-shortcuts.sh     # optional: menu entry + desktop shortcut
./check-dependencies.sh    # prints missing libraries and the matching install command
```

## Compatibility

- **glibc ≥ 2.28**: Ubuntu 20.04+, Debian 10+, Arch, Fedora 30+, openSUSE 15.2+
- Requires the usual Electron runtime libraries: GTK3, NSS, libXScrnSaver, libXtst,
  at-spi2-core, libsecret, ALSA (`check-dependencies.sh` prints the command per distribution)
- Tested on Debian 13 (trixie) + KDE Plasma 6.3 on Wayland, x86_64

## Build from source

Take the upstream source (this port is based on the master snapshot from 2026-11-22), then apply the patch:

```bash
git clone --depth 1 https://github.com/deepseek-ai/deepseek-harness.git
cd deepseek-harness
git apply /path/to/patches/linux-port.patch

# Requires Node.js >= 24.9 and pnpm 11.28.5
pnpm install
cd apps/desktop
pnpm package:linux:x64:unsigned
# artifact: .desktop-build/targets/linux-x64/unsigned-artifacts/*.deb
```

The build downloads Electron and the Node/Python runtime; `ELECTRON_MIRROR` and
`DSH_RESOURCE_DOWNLOAD_TIMEOUT_MS` help on slow networks.

### What the patch changes

`patches/linux-port.patch` — 35 files, +423/−34:

| File | Change |
|---|---|
| `apps/desktop/scripts/desktop-build-paths.mjs` | Accept `linux-x64`; map target to platform/arch |
| `apps/desktop/scripts/package-target.ts` | Target table, types, host guard, serial packing, pnpm 11 argument compatibility |
| `apps/desktop/scripts/electron-builder-config.mjs` | Linux `deb` target, icon, `executableArgs`, bundled `resources/plugins` |
| `apps/desktop/scripts/prepare-runtime.ts`, `prepare-dsh.ts` | Resolve the Electron binary for the *target* platform, not the host |
| `apps/desktop/scripts/prepare-cli.ts` | Platform union type; chmod on every non-Windows platform |
| `apps/desktop/scripts/desktop-package-environment.mjs` | No release policy or signing settings on Linux |
| `apps/desktop-publisher/src/*` | Allow `linux-x64` in the update/upload target enums |
| `apps/desktop/src/main.ts` | Linux tray, hidden menu bar, window icon, localized context menu, logout detection, `SIGTERM` quit |
| `packages/client/locale/src/locales/*.ts` | `brand.localBuild` → "DSH for Linux" in 8 locales |
| `apps/desktop/resources/plugins/dsh-aria2-download/` | Bundled aria2 download plugin (no dependencies, disabled by default) |

## Known limitations

- Unsigned build, no auto-update; upgrade by downloading a newer release
- x86_64 (amd64) only; ARM64 needs a separate build
- Upstream is still alpha (`0.2.3-alpha.1`), so APIs may change
- If upstream ships an official Linux build, this port may stop being maintained
- The bundled plugin needs `aria2c` installed on the system (`apt`/`pacman`/`dnf`)

## License

Upstream and these local changes are released under MIT — see [LICENSE](LICENSE).
"DeepSeek Harness" is a trademark of DeepSeek; it is used here only to describe compatibility and origin.
