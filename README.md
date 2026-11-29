# Krita LTS PPA

Unofficial Krita packages for Ubuntu LTS. Not affiliated with KDE or the
Krita project.

- 26.04 / 24.04 PPA: <https://launchpad.net/~s360/+archive/ubuntu/krita-lts>
- Feedback: <https://github.com/S3608362/krita-lts-ppa/issues>

## Supported releases

| Ubuntu | Krita | Qt/KF | Status |
| --- | --- | --- | --- |
| 26.04 LTS | 6.0.x | Qt6 / KF6 | available |
| 24.04 LTS | 5.3.x | Qt5 / KF5 | pending upload |
| 22.04 LTS | 5.2.16 | Qt5 / KF5 | legacy, no updates |

Only Ubuntu LTS releases are targeted. Krita 6 requires KF6, so 24.04 uses
the Qt5 5.3.x build.

The 22.04 package is a legacy build of Krita 5.2.16. JPEG XL and SeExpr are
disabled because their development libraries are not available in jammy.
Installing those libraries later does not enable the features; Krita would
need to be rebuilt. The 22.04 package receives no updates.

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

### 22.04 (legacy)

```bash
sudo add-apt-repository ppa:s360/krita-lts
sudo apt update
sudo apt install krita
```

This installs the legacy 5.2.16 build. Installation shows a warning that
JPEG XL and SeExpr are unavailable and the package receives no updates.

## Feedback

Report packaging problems here, not to `bugs.kde.org`. Include your Ubuntu
version, `apt-cache policy krita`, the Krita version, and the error/log.

For Krita itself, use the upstream bug tracker.

## Development

GitHub Actions prepares unsigned source packages roughly every three weeks;
the maintainer signs and uploads them. No GPG key or Launchpad credential is
stored in the repository.

Packaging for 26.04 lives in `debian/`; the 24.04 Qt5 packaging lives in
`packaging/24.04/debian/`. Both are prepared from the same Krita 6.0.5 source
archive; 24.04 is built with `BUILD_WITH_QT6=OFF` and reported as Krita 5.3.5.

The packaging is GPL-2.0; Krita is GPL-3.0. See `debian/copyright`.
