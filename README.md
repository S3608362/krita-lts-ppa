# Krita LTS PPA

Unofficial Krita packages for Ubuntu LTS. Not affiliated with KDE or the
Krita project.

- 26.04 PPA: <https://launchpad.net/~s360/+archive/ubuntu/krita-lts>
- 24.04 PPA: <https://launchpad.net/~s360/+archive/ubuntu/krita-lts-24.04>
- Feedback: <https://github.com/S3608362/krita-lts-ppa/issues>

## Supported releases

| Ubuntu | Krita | Qt/KF | Status |
| --- | --- | --- | --- |
| 26.04 LTS | 6.0.x | Qt6 / KF6 | available |
| 24.04 LTS | 5.2.x | Qt5 / KF5 | available |
| 22.04 LTS | 5.2.x | Qt5 / KF5 | planned |

Only LTS releases are targeted. Krita 6 requires KF6, so it is not available
on 24.04/22.04.

## Install

### 26.04

```bash
sudo add-apt-repository ppa:s360/krita-lts
sudo apt update
sudo apt install krita
```

### 24.04

```bash
sudo add-apt-repository ppa:s360/krita-lts-24.04
sudo apt update
sudo apt install krita
```

## Feedback

Report packaging problems here, not to `bugs.kde.org`. Include your Ubuntu
version, `apt-cache policy krita`, the Krita version, and the error/log.

For Krita itself, use the upstream bug tracker.

## Development

GitHub Actions prepares unsigned source packages roughly every three weeks;
the maintainer signs and uploads them. No GPG key or Launchpad credential is
stored in the repository.

The packaging is GPL-2.0; Krita is GPL-3.0. See `debian/copyright`.
