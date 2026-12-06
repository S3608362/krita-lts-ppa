# Krita LTS PPA

Unofficial Krita packages for Ubuntu LTS. Not affiliated with KDE or the
Krita project.

- 26.04 / 24.04 PPA: <https://launchpad.net/~s360/+archive/ubuntu/krita-lts>
- Feedback: <https://github.com/S3608362/krita-lts-ppa/issues>
- 中文说明: [README.zh-CN.md](README.zh-CN.md)

## Supported releases

| Ubuntu | Krita | Qt/KF | Status |
| --- | --- | --- | --- |
| 26.04 LTS | 6.0.x | Qt6 / KF6 | available |
| 24.04 LTS | 5.3.x | Qt5 / KF5 | available |
| 22.04 LTS | — | — | not supported |

Only Ubuntu LTS releases are targeted. Krita 6 requires KF6, so 24.04 uses
the Qt5 5.3.x build.

22.04 is not supported: Krita 5.2.16 requires newer HarfBuzz, immer, lager,
zug, TurboJPEG and unibreak than jammy provides. Use the official Krita
AppImage on 22.04 if a newer version is needed.

### Platforms

Packages are built for **amd64 only**. They also work on Ubuntu derivatives
based on the same release (for example Linux Mint 22.x or Pop!_OS 24.04) as
long as they use Ubuntu's own Qt/KF packages. Derivatives that ship their own
newer Qt/KF, such as KDE neon, are not supported. arm64 is not built yet.

## Install

### 26.04

```bash
sudo add-apt-repository ppa:s360/krita-lts
sudo apt update
sudo apt install krita
```

### 24.04

```bash
sudo add-apt-repository ppa:s360/krita-lts
sudo apt update
sudo apt install krita
```

The 24.04 package is published from the `noble` series of the same PPA.

## G'MIC plugin

These packages do not include the G'MIC-Qt plugin (`krita_gmic_qt.so`). Without
a compatible plugin, the G'MIC filters are not available; Krita 6 needs a
plugin built against Qt6.

The `krita-gmic` package in the Ubuntu archive is built for Krita 5 / Qt5 and
is not compatible with the Krita 6 packages here. Building a Qt6 plugin is
possible, but it means shipping the G'MIC sources inside the Krita package.

If you need G'MIC, open an issue with your Ubuntu release and how you use it.
If enough people need it, it will be added.

## Feedback

Report packaging problems here, not to `bugs.kde.org`. Include your Ubuntu
version, `apt-cache policy krita`, the Krita version, and the error/log.

For Krita itself, use the upstream bug tracker.

## Development

GitHub Actions prepares unsigned source packages roughly every three weeks,
verifies the upstream KDE tarball signature, and publishes both target
packages in one release. The maintainer signs and uploads them. No GPG key or
Launchpad credential is stored in the repository.

Packaging for 26.04 lives in `debian/`; the 24.04 Qt5 packaging lives in
`packaging/24.04/debian/`. Both are prepared from the same Krita 6.0.5 source
archive; 24.04 is built with `BUILD_WITH_QT6=OFF` and reported as Krita 5.3.5.

The packaging is GPL-2.0; Krita is GPL-3.0. See `debian/copyright`.
