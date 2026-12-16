# 🛡️ AnonymousService

[![Published by](https://img.shields.io/badge/Published%20by-Anonymous%20(4n0nym0us--tr)-blue)](https://github.com/4n0nym0us-tr)
[![Windows](https://img.shields.io/badge/Windows-7%2F8%2F10%2F11-0078D6?logo=windows)](#-windows)
[![Linux](https://img.shields.io/badge/Linux-apt%20%7C%20dnf%20%7C%20pacman%20%7C%20zypper%20%7C%20apk-FCC624?logo=linux)](#-linux)
[![Python](https://img.shields.io/badge/Python-3.x-3776AB?logo=python)](#-installer-launcher-python)
[![Mirror](https://img.shields.io/badge/Mirror-git.anonsec.tr-orange)](https://git.anonsec.tr/anonsec/anonymousservice)

> **Passive Deep Packet Inspection (DPI) blocker & active DPI circumvention utility**
>
> **Author / Publisher:** Anonymous — `4n0nym0us-tr`

---

## 📑 Table of Contents

- [🇬🇧 English](#-english)
  - [What is it?](#what-is-it)
  - [Key features](#key-features)
  - [Windows](#-windows)
  - [Linux](#-linux)
  - [Installer launcher (Python)](#-installer-launcher-python)
  - [Project layout](#project-layout)
  - [Disclaimer](#disclaimer)
  - [License](#license)
- [🇹🇷 Türkçe](#-türkçe)
  - [Nedir?](#nedir)
  - [Temel özellikler](#temel-özellikler)
  - [Windows](#-windows-1)
  - [Linux](#-linux-1)
  - [Kurulum başlatıcısı (Python)](#-kurulum-başlatıcısı-python)
  - [Proje yapısı](#proje-yapısı)
  - [Sorumluluk reddi](#sorumluluk-reddi)
  - [Lisans](#lisans)
- [🔗 Links](#-links)

---

# 🇬🇧 English

## What is it?

**AnonymousService** is a DPI circumvention utility that combines **passive DPI blocking** (dropping/ignoring DPI probe packets) with **active DPI circumvention** (fragmenting and modifying outbound packets so middleboxes cannot reassemble or match blocked signatures).

- **Windows build:** a transparent service built on the **WinDivert** kernel driver.
- **Linux build:** a **ByeDPI**-based local SOCKS5 proxy with automatic distro/arch detection.

## Key features

- 🖥️ **Windows:** auto-detects `x86` / `x86_64`, installs an auto-starting service, ships a ready-to-use domain blacklist.
- 🐧 **Linux:** auto-detects distro family (`apt`, `dnf`/`yum`, `pacman`, `zypper`, `apk`) and architecture (`x86_64`, `i686`, `aarch64`, `armv7l`, `armv6`, `mips`, `mipsel`, `powerpc`).
- 🌐 **Yandex DNS** resolver family (`77.88.8.8` / `2a02:6b8::feed:0ff`) on both platforms.
- 📋 Domain blacklist (`b.txt`) — Discord family by default.
- 🐍 Cross-platform **Python installer launcher**.
- ⚡ One-click install / uninstall on both platforms.

---

## 🪟 Windows

### Requirements
- Windows 7 / 8 / 10 / 11 (x86 or x64).
- Administrator privileges.

### Installation
1. Extract the release archive to a folder (e.g. `C:\AnonymousService`).
2. Right-click `install.cmd` → **Run as administrator** (or `python install.py`).

The script will stop/remove any previous instance, detect your architecture, create the `AnonymousService` Windows service (auto-start), and start it.

Equivalent command (auto-generated):
```cmd
sc create "AnonymousService" binPath= "\"<path>\anonymous.exe\" -5 --dns-addr 77.88.8.8 --dns-port 1253 --dnsv6-addr 2a02:6b8::feed:0ff --dnsv6-port 1253 --blacklist \"<path>\b.txt\"" start= "auto"
```

### Uninstallation
Run `remove.cmd` as administrator (or `python uninstall.py`).

### Configuration
- **DNS resolver:** edit `--dns-addr`, `--dns-port`, `--dnsv6-addr`, `--dnsv6-port` in `install.cmd`.
- **Blacklist:** edit `b.txt` (one domain per line; wildcards supported).
- **Mode:** the `-5` flag selects the circumvention strategy.

### Default blacklist (`b.txt`)
Targets Discord-related domains (`discord.com`, `discordapp.com`, `discord.media`, `discord.gg`, … and their wildcards).

### Troubleshooting
- **Service fails to start:** run `install.cmd` as Administrator.
- **SmartScreen / driver warning:** WinDivert installs a kernel driver — allow it if prompted.
- **No effect:** check `sc query AnonymousService` and that your adapter is active.
- **Reinstall:** re-run `install.cmd`; it cleanly removes the previous instance first.

---

## 🐧 Linux

### Requirements
- A supported distro: Debian/Ubuntu, Fedora/RHEL, Arch, openSUSE, Alpine (and derivatives).
- `systemd` + root privileges.

### Installation
```bash
sudo bash linux/install.sh
# or
python install.py
```

The installer auto-detects distro family and architecture, installs dependencies (`curl`, `tar`, `ca-certificates`), downloads the matching **ByeDPI** binary, installs it to `/opt/anonymousservice`, configures **Yandex DNS** (`77.88.8.8` / `2a02:6b8::feed:0ff`) in `/etc/resolv.conf` (original backed up), and enables a systemd service.

### Uninstallation
```bash
sudo bash linux/remove.sh
# or
python uninstall.py
```
Restores the original `/etc/resolv.conf`.

### Offline installation
Bundled ByeDPI binaries for all supported architectures are shipped under `linux/bin/<arch>/ciadpi`. The installer uses the bundled binary when available (no network required) and only downloads when it is missing.

### Usage
Linux build runs as a **local SOCKS5 proxy** on `127.0.0.1:1080`. Point your browser/system proxy to it. DPI bypass is applied to the domains listed in `b.txt` (via `--hosts`).

### Configuration
Edit `/opt/anonymousservice/anonymousservice.conf`, then:
```bash
sudo systemctl restart anonymousservice
```

> ⚠️ Unlike the Windows build (transparent via WinDivert), the Linux build works as a SOCKS5 proxy.

---

## 🚀 Quick start (Windows)

Run **`AnonymousService-Launcher.exe`** as Administrator for a simple install/remove menu.

## 🐍 Installer launcher (Python)

A cross-platform Python launcher is provided for convenience:

```bash
python install.py        # install
python uninstall.py      # uninstall
```

**Requirement:** Python 3.6+ (standard library only; see `requirements.txt` and `.python-version`).
**Offline:** bundled installers are provided under `python/` (Python 3.12.7).

It auto-detects the OS and architecture and delegates to the native installer. Administrator/root privileges are required.

---

## 📁 Project layout

```
AnonymousService/
├── install.py             # cross-platform installer launcher
├── uninstall.py           # cross-platform uninstaller launcher
├── windows/
│   ├── b.txt              # domain blacklist
│   ├── install.cmd        # Windows one-click installer (run as admin)
│   ├── remove.cmd         # Windows one-click uninstaller (run as admin)
│   ├── x86/               # 32-bit Windows binaries
│   │   ├── anonymous.exe
│   │   ├── WinDivert.dll
│   │   ├── WinDivert32.sys
│   │   └── WinDivert64.sys
│   └── x86_64/           # 64-bit Windows binaries
│       ├── anonymous.exe
│       ├── WinDivert.dll
│       └── WinDivert64.sys
├── requirements.txt       # Python dependency note (stdlib only)
├── .python-version        # recommended Python version
├── python/                # bundled Python installers (offline)
│   ├── README.txt
│   ├── windows/python-3.12.7-amd64.exe
│   └── linux/Python-3.12.7.tgz
└── linux/
    ├── b.txt              # domain blacklist
    ├── install.sh         # Linux installer (auto-detect distro/arch)
    ├── remove.sh          # Linux uninstaller
    └── bin/               # bundled ByeDPI binaries (offline)
        ├── x86_64/ciadpi
        ├── i686/ciadpi
        ├── aarch64/ciadpi
        ├── armv7l/ciadpi
        ├── armv6/ciadpi
        ├── mips/ciadpi
        ├── mipsel/ciadpi
        └── powerpc/ciadpi
```

---

## ⚠️ Disclaimer

This software is provided for **educational and research purposes**. Network circumvention may be restricted or illegal in some jurisdictions. The author/publisher (`Anonymous — 4n0nym0us-tr`) is not responsible for any misuse or legal consequences. Use responsibly and in compliance with your local laws.

---

## 📄 License

No explicit license is provided. All rights reserved by the author/publisher unless stated otherwise. Contact `4n0nym0us-tr` for licensing questions.

---

# 🇹🇷 Türkçe

## Nedir?

**AnonymousService**, **pasif DPI engelleme** (DPI prob paketlerini düşürme/yoksayma) ile **aktif DPI aşma** (paketleri parçalama ve değiştirme) işlemlerini birleştiren bir DPI aşma aracıdır.

- **Windows sürümü:** **WinDivert** çekirdek sürücüsü üzerine kurulu şeffaf (transparent) servis.
- **Linux sürümü:** otomatik dağıtım/mimari tespitli **ByeDPI** tabanlı yerel SOCKS5 proxy.

## Temel özellikler

- 🖥️ **Windows:** `x86` / `x86_64` otomatik algılama, otomatik başlayan servis, hazır alan adı kara listesi.
- 🐧 **Linux:** dağıtım ailesi (`apt`, `dnf`/`yum`, `pacman`, `zypper`, `apk`) ve mimari (`x86_64`, `i686`, `aarch64`, `armv7l`, `armv6`, `mips`, `mipsel`, `powerpc`) otomatik algılama.
- 🌐 Her iki platformda **Yandex DNS** çözümleyici ailesi (`77.88.8.8` / `2a02:6b8::feed:0ff`).
- 📋 Alan adı kara listesi (`b.txt`) — varsayılan olarak Discord ailesi.
- 🐍 Platformlar arası **Python kurulum başlatıcısı**.
- ⚡ Her iki platformda tek tıkla kurulum / kaldırma.

---

## 🪟 Windows

### Gereksinimler
- Windows 7 / 8 / 10 / 11 (x86 veya x64).
- Yönetici yetkileri.

### Kurulum
1. Yayın arşivini bir klasöre çıkarın (örn. `C:\AnonymousService`).
2. `install.cmd` dosyasına sağ tıklayın → **Yönetici olarak çalıştır** (veya `python install.py`).

Betik önceki örneği durdurur/siler, mimariyi algılar, `AnonymousService` Windows servisini (otomatik başlangıç) oluşturur ve başlatır.

Betikin ürettiği eşdeğer komut:
```cmd
sc create "AnonymousService" binPath= "\"<yol>\anonymous.exe\" -5 --dns-addr 77.88.8.8 --dns-port 1253 --dnsv6-addr 2a02:6b8::feed:0ff --dnsv6-port 1253 --blacklist \"<yol>\b.txt\"" start= "auto"
```

### Kaldırma
`remove.cmd` dosyasını yönetici olarak çalıştırın (veya `python uninstall.py`).

### Yapılandırma
- **DNS çözümleyici:** `install.cmd` içindeki `--dns-addr`, `--dns-port`, `--dnsv6-addr`, `--dnsv6-port` değerlerini düzenleyin.
- **Kara liste:** `b.txt` dosyasını düzenleyin (her satırda bir alan adı; joker karakterler desteklenir).
- **Mod:** `-5` bayrağı aşma stratejisini seçer.

### Varsayılan kara liste (`b.txt`)
Discord ile ilgili alan adlarını hedefler (`discord.com`, `discordapp.com`, `discord.media`, `discord.gg`, … ve jokerleri).

### Sorun giderme
- **Servis başlamıyor:** `install.cmd`'yi Yönetici olarak çalıştırın.
- **SmartScreen / sürücü uyarısı:** WinDivert çekirdek sürücüsü yükler; istenirse izin verin.
- **Etki yok:** `sc query AnonymousService` ve ağ adaptörünüzü kontrol edin.
- **Yeniden kurulum:** `install.cmd`'yi tekrar çalıştırın; önceki örneği temizce kaldırır.

---

## 🐧 Linux

### Gereksinimler
- Desteklenen dağıtım: Debian/Ubuntu, Fedora/RHEL, Arch, openSUSE, Alpine (ve türevleri).
- `systemd` + yönetici (root) yetkisi.

### Kurulum
```bash
sudo bash linux/install.sh
# veya
python install.py
```

Kurulum betiği dağıtım ailesini ve mimariyi otomatik algılar, bağımlılıkları (`curl`, `tar`, `ca-certificates`) kurar, uygun **ByeDPI** ikili dosyasını indirir, `/opt/anonymousservice` altına kurar, `/etc/resolv.conf`'u **Yandex DNS**'e (`77.88.8.8` / `2a02:6b8::feed:0ff`) geçirir (orijinal yedeklenir) ve bir systemd servisi etkinleştirir.

### Kaldırma
```bash
sudo bash linux/remove.sh
# veya
python uninstall.py
```
Orijinal `/etc/resolv.conf` geri yüklenir.

### Çevrimdışı kurulum
Desteklenen tüm mimariler için paketlenmiş ByeDPI ikili dosyaları `linux/bin/<mimari>/ciadpi` altında sunulur. Kurulum betiği mevcutsa paketlenmiş ikiliyi kullanır (ağ gerekmez), yoksa indirir.

### Kullanım
Linux sürümü `127.0.0.1:1080` üzerinde **yerel SOCKS5 proxy** olarak çalışır. Tarayıcınızı/sistem proxy'nizi buna yönlendirin. DPI aşma, `b.txt` içinde listelenen alan adlarına uygulanır (`--hosts`).

### Yapılandırma
`/opt/anonymousservice/anonymousservice.conf` dosyasını düzenleyin, ardından:
```bash
sudo systemctl restart anonymousservice
```

> ⚠️ Windows sürümü (WinDivert ile) şeffaf çalışırken, Linux sürümü SOCKS5 proxy olarak çalışır.

---

## 🐍 Kurulum başlatıcısı (Python)

Platformlar arası bir Python başlatıcısı sunulmuştur:

```bash
python install.py        # kurulum
python uninstall.py      # kaldırma
```

**Gereksinim:** Python 3.6+ (yalnızca standart kütüphane; bkz. `requirements.txt` ve `.python-version`).
**Çevrimdışı:** `python/` altında paketlenmiş kurulum dosyaları (Python 3.12.7) sunulur.

İşletim sistemini ve mimariyi otomatik algılar ve uygun yerel kurulum betiğine yönlendirir. Yönetici (root) yetkisi gerekir.

---

## 📁 Proje yapısı

```
AnonymousService/
├── install.py             # platformlar arası kurulum başlatıcısı
├── uninstall.py           # platformlar arası kaldırma başlatıcısı
├── windows/
│   ├── b.txt              # alan adı kara listesi
│   ├── install.cmd        # Windows tek tıkla kurulum (yönetici olarak çalıştır)
│   ├── remove.cmd         # Windows tek tıkla kaldırma (yönetici olarak çalıştır)
│   ├── x86/               # 32-bit Windows ikili dosyalar
│   │   ├── anonymous.exe
│   │   ├── WinDivert.dll
│   │   ├── WinDivert32.sys
│   │   └── WinDivert64.sys
│   └── x86_64/           # 64-bit Windows ikili dosyalar
│       ├── anonymous.exe
│       ├── WinDivert.dll
│       └── WinDivert64.sys
├── requirements.txt       # Python bağımlılık notu (yalnızca stdlib)
├── .python-version        # önerilen Python sürümü
├── python/                # paketlenmiş Python kurulum dosyaları (çevrimdışı)
│   ├── README.txt
│   ├── windows/python-3.12.7-amd64.exe
│   └── linux/Python-3.12.7.tgz
└── linux/
    ├── b.txt              # alan adı kara listesi
    ├── install.sh         # Linux kurulum (dağıtım/mimari otomatik algılama)
    ├── remove.sh          # Linux kaldırma
    └── bin/               # paketlenmiş ByeDPI ikili dosyaları (çevrimdışı)
        ├── x86_64/ciadpi
        ├── i686/ciadpi
        ├── aarch64/ciadpi
        ├── armv7l/ciadpi
        ├── armv6/ciadpi
        ├── mips/ciadpi
        ├── mipsel/ciadpi
        └── powerpc/ciadpi
```

---

## ⚠️ Sorumluluk reddi

Bu yazılım **eğitim ve araştırma amaçlı** sunulmuştur. Ağ aşma işlemleri bazı yargı bölgelerinde kısıtlanabilir veya yasak olabilir. Yazar/yayınlayıcı (`Anonymous — 4n0nym0us-tr`) kötüye kullanım veya yasal sonuçlardan sorumlu tutulamaz. Sorumlu ve yerel yasalara uygun kullanın.

---

## 📄 Lisans

Açık bir lisans belirtilmemiştir. Aksi belirtilmedikçe tüm haklar yazar/yayınlayıcıya aittir. Lisanslama soruları için `4n0nym0us-tr` ile iletişime geçin.

---

## 🔗 Links

- **Repository (GitHub):** https://github.com/4n0nym0us-tr/AnonymousService
- **Mirror (self-hosted):** https://git.anonsec.tr/anonsec/anonymousservice
- **Releases:** https://github.com/4n0nym0us-tr/AnonymousService/releases
- **Published by:** Anonymous — `4n0nym0us-tr`