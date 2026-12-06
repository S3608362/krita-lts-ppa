# Krita LTS PPA

非官方的 Krita Ubuntu LTS 软件包，与 KDE 或 Krita 项目无隶属关系。

- 26.04 / 24.04 PPA：<https://launchpad.net/~s360/+archive/ubuntu/krita-lts>
- 问题反馈：<https://github.com/S3608362/krita-lts-ppa/issues>
- English: [README.md](README.md)

## 支持的版本

| Ubuntu | Krita | Qt/KF | 状态 |
| --- | --- | --- | --- |
| 26.04 LTS | 6.0.x | Qt6 / KF6 | 可用 |
| 24.04 LTS | 5.3.x | Qt5 / KF5 | 可用 |
| 22.04 LTS | — | — | 不支持 |

只面向 Ubuntu LTS。Krita 6 需要 KF6，因此 24.04 使用 Qt5 的 5.3.x 构建。

22.04 不受支持：Krita 5.2.16 需要比 jammy 提供的更新的 HarfBuzz、immer、
lager、zug、TurboJPEG 和 unibreak。如果需要在 22.04 上使用较新的 Krita，
请使用官方 AppImage。

### 平台

目前只构建 **amd64**，还没有 arm64 包。

这些包在 Ubuntu 26.04 和 24.04 本身上构建和测试。基于同一版本的 Ubuntu
衍生版通常可以使用，前提是它们使用 Ubuntu 自己的 Qt/KF 包：

- Linux Mint 22.x（基于 24.04）
- Pop!_OS 24.04
- Kubuntu、Xubuntu、Lubuntu 等官方风味版（它们本身就是 Ubuntu）

不支持：

- 22.04 及更早版本：依赖库太旧。
- 自带更新版 Qt/KF 的衍生版，例如 KDE neon：可能冲突，或需要降级系统库。
- arm64（树莓派、ARM 笔记本、ARM 虚拟机）：没有发布包。

如果你需要 arm64，请开 issue 说明设备和 Krita 的使用场景。需求足够多的话会
加上，和 G'MIC 插件一样。

## 安装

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

24.04 的包发布在同一个 PPA 的 `noble` 系列下。

## G'MIC 插件

这些软件包**不包含** G'MIC-Qt 插件（`krita_gmic_qt.so`）。没有兼容的插件时，
Krita 里不会出现 G'MIC 滤镜；Krita 6 需要基于 Qt6 构建的插件。

Ubuntu 软件源里的 `krita-gmic` 是为 Krita 5 / Qt5 构建的，与这里的 Krita 6
包不兼容。为这些包构建 Qt6 插件是可行的，但需要把 G'MIC 源码一并打进 Krita
包中。

如果你需要 G'MIC，请开一个 issue，说明你的 Ubuntu 版本和使用场景。需求足够
多的话会加上。

## 问题反馈

打包问题请提到本仓库，不要提到 `bugs.kde.org`。请附上 Ubuntu 版本、
`apt-cache policy krita` 的输出、Krita 版本以及错误日志。

Krita 本身的问题请使用上游的 bug 跟踪器。

## 开发

GitHub Actions 大约每三周准备一次未签名的源码包，校验上游 KDE tarball 的
签名，并在一个 Release 中同时发布两个目标包。维护者负责签名和上传。仓库中
不保存 GPG 私钥或 Launchpad 凭据。

26.04 的打包在 `debian/`；24.04 的 Qt5 打包在 `packaging/24.04/debian/`。
两者都基于同一份 Krita 6.0.5 源码包；24.04 使用 `BUILD_WITH_QT6=OFF` 构建，
版本号显示为 Krita 5.3.5。

打包本身为 GPL-2.0；Krita 为 GPL-3.0。详见 `debian/copyright`。
