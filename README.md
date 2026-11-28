# Krita LTS PPA

Unofficial Krita packages for Ubuntu LTS, built from the Ubuntu/Debian
packaging with newer upstream releases.

**This project is not affiliated with KDE or the Krita project.**

- PPA: <https://launchpad.net/~s360/+archive/ubuntu/krita-lts>
- Packaging bugs: <https://github.com/S3608362/krita-lts-ppa/issues>

## Supported releases

| Ubuntu | Krita | Build | Status |
| --- | --- | --- | --- |
| 26.04 LTS | 6.0.x | Qt 6 / KF6 | active (`main`) |
| 24.04 LTS | 5.2.x | Qt 5 / KF5 | active (`ubuntu/24.04`) |
| 22.04 LTS | 5.2.x | Qt 5 / KF5 | planned |

Only LTS releases are targeted. No packages are provided for interim Ubuntu
releases.

## Install

```bash
sudo add-apt-repository ppa:s360/krita-lts
sudo apt update
sudo apt install krita
```

## Where to report problems

This repository is the issue tracker for **packaging problems**:

- installation or dependency errors;
- packages missing files;
- PPA version not upgrading;
- build failures specific to this PPA.

Please include:

- Ubuntu version;
- `apt-cache policy krita`;
- Krita version from `Help -> About Krita`;
- the exact error or log.

**Do not report PPA packaging problems to `bugs.kde.org`.** Bugs in Krita
itself belong upstream; packaging problems belong here.

## How this repository works

The repository only **detects new upstream releases and prepares source
packages**. It does not sign packages and does not upload to Launchpad.

A scheduled GitHub Actions workflow runs roughly every three weeks (1st and
22nd of each month, 03:00 UTC). It builds a matrix for both supported LTS
branches. For each branch it:

1. checks `download.kde.org/stable/krita/` for a newer release
   (6.0.x on `main`, 5.2.x on `ubuntu/24.04`);
2. compares it with the version already published in the PPA;
3. downloads the upstream tarball;
4. refreshes `debian/changelog` and validates the Debian patches;
5. generates `.dsc`, `.debian.tar.xz` and `_source.changes`;
6. publishes those files on the GitHub Releases page.

The maintainer then downloads the source package from the latest release,
signs it with the packaging key, and uploads it to the PPA:

```bash
debsign -kE655C3B38610034FB9EA2BDE484620E9DBD1AFC6 \
  krita_x.y.z-0ubuntu1~ppa1~26.04.1_source.changes
dput ppa:s360/krita-lts \
  krita_x.y.z-0ubuntu1~ppa1~26.04.1_source.changes
```

No GPG private key or Launchpad credential is stored in GitHub Actions.

## Repository layout

```text
main                    26.04 packaging (Krita 6.0.x, Qt6)
ubuntu/24.04            24.04 packaging (Krita 5.2.x, Qt5)
scripts/prepare-source.sh
.github/workflows/prepare-source.yml
```

The upstream tarball is not committed. It is downloaded by the workflow and
ignored by `.gitignore`.

## License

The packaging is distributed under GPL-2.0. Krita itself is GPL-3.0; see
`debian/copyright` for the complete copyright information.
