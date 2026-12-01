# Dolphin for macOS (Apple Silicon)

> **Work in progress.** This build is young and has only been tested on a few Macs. Feedback, bug reports and suggestions are welcome as [issues](https://github.com/sebastian-lapuschkin-sideprojects/dolphin-on-mac/issues).

This is an unofficial build of [KDE Dolphin](https://apps.kde.org/dolphin/) 26.08.3 for Apple Silicon Macs. It includes the F4 terminal panel and Quick Look thumbnails. This repository contains only the build recipe, a small thumbnailer plugin and the post-processing script. The DMG is attached to the [releases](https://github.com/sebastian-lapuschkin-sideprojects/dolphin-on-mac/releases).

## Download and first launch

<a href="https://github.com/sebastian-lapuschkin-sideprojects/dolphin-on-mac/releases/latest/download/Dolphin-macOS-arm64.dmg"><img src="assets/download-dolphin.png" width="128" alt="Download Dolphin for macOS (Apple Silicon)"></a>

**[Download Dolphin for macOS (Apple Silicon)](https://github.com/sebastian-lapuschkin-sideprojects/dolphin-on-mac/releases/latest/download/Dolphin-macOS-arm64.dmg)**. The SHA-256 checksum is attached to the [release](https://github.com/sebastian-lapuschkin-sideprojects/dolphin-on-mac/releases/latest).

- **Requirements:** a Mac with Apple Silicon (M1 or later) and macOS 14.4 or later. Intel Macs are not supported.
- **Installation:** open the DMG and drag `Dolphin.app` onto `Applications`.
- **First launch:** the app is signed ad hoc, but it is neither signed with a Developer ID nor notarized, so macOS blocks it after a download. Allow it once in *System Settings › Privacy & Security › Open Anyway*, or remove the quarantine flag:
  ```bash
  xattr -dr com.apple.quarantine /Applications/Dolphin.app
  ```

## What works

- Browsing, tabs, split view, the Places panel, search and the KIO protocols (SFTP, SMB, WebDAV and others) all work.
- **F4 terminal:** it opens a shell in the current folder and follows navigation.
- **Thumbnails:**
  - KDE's own plugins handle images (including HEIC, AVIF, JPEG XL and WebP), videos (including iPhone HEVC), audio covers, comics, e-books, OpenDocument and 3MF.
  - The added Quick Look plugin handles PDF, camera RAW, Microsoft Office, iWork, STL/OBJ/USDZ and fonts.
- The German and other translations are included. The UI follows the macOS language setting.

## Known limitations

- Dolphin runs next to Finder and does not replace it as the system file manager.
- The bundle is large (about 530 MB installed) because Craft also packs command-line tools that Dolphin does not need.
- If a KDE Craft tree exists at `~/CraftRoot` on the same Mac, the F4 terminal starts in `/` and does not follow navigation. The cause has not been found. Renaming the build tree (for example to `~/CraftRoot.off`) fixes it.

## Choices and why

- **KDE Craft as the build system.** Craft is KDE's official cross-platform build tool, and KDE publishes a macOS arm64 binary cache for it. Only Dolphin, Konsole and a few Qt modules are compiled locally, so a build takes minutes instead of hours. The KDE Homebrew tap stops at Dolphin 23.08 on KF5, and MacPorts has no KF6.
- **Konsole as an extra dependency.** Dolphin's terminal panel is compiled in on macOS (`HAVE_TERMINAL`), but it needs `konsolepart` at runtime. The patch in `patches/` makes Konsole a runtime dependency of Dolphin, so Craft bundles it. Konsole is not in the macOS binary cache and is built from source.
- **kioworker in `Contents/MacOS`.** KIO looks for `kioworker` there, but Craft installs it to `Contents/MacOS/kf6`. Without the copy, KIO falls back to in-process workers and thumbnails break.
- **Info.plist metadata.** Craft leaves the bundle identifier, name and version empty. They are set to `org.kde.dolphin`, `Dolphin` and the release version.
- **Quick Look instead of more KDE thumbnailers.** KDE's PDF and RAW thumbnailers (kdegraphics-thumbnailers) have no Craft blueprint. A small KIO plugin that asks macOS Quick Look covers these formats and more, and it shows the same previews as Finder on each Mac.
- **Plugin location `Contents/MacOS/kf6/thumbcreator`.** KIO assigns each MIME type to the first plugin it finds, and this folder is searched before `Contents/PlugIns`. That lets the Quick Look plugin win over `opendocumentthumbnail` for Microsoft Office files, because that plugin only reads embedded thumbnails, which most Office files lack. 3MF is left to `opendocumentthumbnail`, because Quick Look has no 3MF thumbnails.
- **Signing.** The bundle is signed ad hoc after post-processing. A Developer ID and notarization would remove the Gatekeeper step but require a paid Apple developer account.
- **Compression.** The DMG uses ULMO (LZMA), which is about 20 % smaller than the default UDZO.

## Build recipe

1. **Prerequisites:** an Apple Silicon Mac with the Xcode Command Line Tools (full Xcode is not needed), Homebrew Python 3.11 or newer, and about 6 GB of free disk space.
2. **Bootstrap Craft.** Craft refuses older Python versions, so use Homebrew's Python explicitly:
   ```bash
   curl -L https://invent.kde.org/packaging/craft/-/raw/master/setup/CraftBootstrap.py -o CraftBootstrap.py
   /opt/homebrew/bin/python3 CraftBootstrap.py --prefix ~/CraftRoot --use-defaults
   ```
3. **Build, package and post-process.** The script runs in bash, because `craftenv.sh` fails when sourced from zsh. It applies the blueprint patch, runs `craft konsole dolphin` and `craft --package dolphin`, builds the Quick Look plugin and calls `scripts/postprocess.sh`:
   ```bash
   scripts/build.sh
   ```
   The result is `build/Dolphin-<version>-macOS-arm64.dmg` with a `.sha256` file next to it.
4. **Test:** rename `~/CraftRoot` before testing the F4 terminal (see the limitations above), and rename it back before the next build, because Craft hardcodes its path.

## Repository layout

- `scripts/build.sh`: the end-to-end build after the Craft bootstrap.
- `scripts/postprocess.sh`: turns Craft's DMG into the shareable DMG (kioworker, Info.plist, Quick Look plugin, signing, ULMO).
- `patches/dolphin-bundle-konsole.patch`: adds Konsole as a runtime dependency in Craft's Dolphin blueprint.
- `quicklook-thumbnailer/`: the KIO thumbnail plugin (C++ and Objective-C++, KF6).

## Source code and licenses

- Dolphin, Konsole, the KDE Frameworks, Qt, FFmpeg and the other bundled components are licensed under their own terms (mostly GPL and LGPL). Their source code is available from [invent.kde.org](https://invent.kde.org), [download.kde.org](https://download.kde.org) and the respective upstream projects. Craft keeps the exact source archives it used in `~/CraftRoot/download/archives`.
- The files in this repository are licensed under the GPL-3.0-or-later (see `LICENSE`), except for the download button.
- The download button `assets/download-dolphin.png` is derived from Dolphin's app icon (© 2016 Alessandro Longo, 2025 Darshan Phaldesai) and keeps its license, LGPL-3.0-only or a later LGPL version accepted by KDE e.V.
- This project is not affiliated with KDE e.V.
