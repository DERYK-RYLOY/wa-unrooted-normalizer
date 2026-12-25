<p align="center">
  <img src="assets/hero.svg" alt="WhatsApp Unrooted Normalizer — WhatsApp logo and Magisk logo floating in space" width="100%">
</p>

<h1 align="center">WhatsApp Unrooted Normalizer</h1>

<p align="center">
  <b>Root stays yours. WhatsApp sees a clean, unrooted phone.</b>
</p>

<p align="center">
  <a href="https://github.com/DERYK-RYLOY/wa-unrooted-normalizer/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/DERYK-RYLOY/wa-unrooted-normalizer?color=25D366&label=release"></a>
  <a href="https://github.com/DERYK-RYLOY/wa-unrooted-normalizer/blob/main/LICENSE"><img alt="License GPL-3.0" src="https://img.shields.io/badge/license-GPL--3.0-00E0C6"></a>
  <img alt="Platform Android 10+" src="https://img.shields.io/badge/Android-10%2B-3DDC84?logo=android&logoColor=white">
  <img alt="Magisk 27+" src="https://img.shields.io/badge/Magisk-27%2B-00AF9C">
  <a href="https://github.com/DERYK-RYLOY/wa-unrooted-normalizer/stargazers"><img alt="GitHub stars" src="https://img.shields.io/github/stars/DERYK-RYLOY/wa-unrooted-normalizer?style=flat&color=ffd166"></a>
</p>

A Magisk module that lets **WhatsApp** keep working on a rooted phone **without removing root, locking the bootloader, or touching your other modules**. It isolates WhatsApp with Zygisk + DenyList, spoofs boot-state properties, and includes the **PIF Fork** fingerprint engine for Play Integrity.

---

## Features

- **WhatsApp-only isolation** — Magisk mounts and Zygisk injection are hidden from `com.whatsapp` and `com.whatsapp.w4b` (WhatsApp Business) through DenyList. Other apps aren't forced onto the list.
- **Keeps root intact** — never uninstalls Magisk, never touches your bootloader, never relocks anything.
- **Leaves other modules alone** — doesn't move, restore, or delete files from other modules or apps they hide. Your debloat stays your debloat.
- **Enables Zygisk + DenyList** automatically as part of setup (toggles in `magisk.db`).
- **Boot-state spoofing** — verified boot state, flash lock, vbmeta state, debug flags, SELinux, build tags, and OEM-specific properties are normalized at boot.
- **PIF Fork v19 engine** — Zygisk companion (`classes.dex` + `zygisk/*.so`) plus `autopif4.sh` to refresh a working Play Integrity fingerprint. Action button refreshes the fingerprint and restarts GMS.
- **Install-safe** — if WhatsApp isn't installed yet, the module watches for its install for up to 15 minutes after boot and adds it to DenyList automatically; every boot re-checks.
- **Diagnostics built in** — run the doctor script to see module state, DenyList entries, boot props, and recent PIF logs.
- **No telemetry** — nothing is collected, phoned home, or uploaded.

## Requirements

| Item | Requirement |
| --- | --- |
| Android | 10 or newer (modules need Magisk 27+; Zygisk path needs ARM64 or ARM32) |
| Root | Magisk **27.0+** with **Zygisk** enabled (the module turns Zygisk on itself) |
| App | WhatsApp (`com.whatsapp`) and/or WhatsApp Business (`com.whatsapp.w4b`) from the official store |
| Optional | Google Play Services + Play Store for the Play Integrity fingerprint path |

> On Android versions or ROMs with **hardware-backed Play Integrity**, no Magisk module can guarantee a passing verdict by itself — a valid keybox is required at the platform level. PIF Fork raises your compatibility significantly (basic/device verdicts, many apps) and uses certified fingerprints, but it is not a universal bypass. See [FAQ](docs/FAQ.md).

## Install

1. Download `WA-Unrooted-Normalizer-v1.1.0.zip` from the [latest release](https://github.com/DERYK-RYLOY/wa-unrooted-normalizer/releases/latest).
2. Open **Magisk → Modules → Install from storage** and select the zip.
3. Reboot.
4. Open WhatsApp normally. If it was already installed, it is already on DenyList.

Full walkthrough: [docs/INSTALL.md](docs/INSTALL.md).

### After install (optional but recommended)

- **Magisk → Modules → WhatsApp Unrooted Normalizer → Action** refreshes the Play Integrity fingerprint and restarts GMS.
- Run the doctor in a root shell:

  ```sh
  su -c sh /data/adb/modules/wa_unrooted/wa_doctor.sh
  ```

  It prints module status, Magisk Zygisk/DenyList state, DenyList entries, boot properties, and the last PIF log lines.

## What it fixes — and what it doesn't

**Handled**
- WhatsApp complaining about root / modified device caused by visible Magisk mounts or Zygisk injection.
- Boot-state signals (unlocked bootloader flags, `ro.debuggable`, build tags, SELinux state, OEM warranty bits).
- Play Integrity fingerprint freshness via PIF Fork.

**Not guaranteed**
- 100% Play Integrity `MEETS_STRONG_INTEGRITY` on unlocked bootloaders or Android 13+ with hardware-backed checks.
- Account bans are a WhatsApp policy matter; using a rooted device is your choice and your risk.
- Hiding root from apps other than WhatsApp (add those to DenyList yourself if you want the same isolation).
- Delayed WhatsApp notifications on phones without Play Services in the background — that's a Google push dependency, not a root one.

## How it works

1. `customize.sh` enables Zygisk, enables DenyList, adds WhatsApp packages, and excludes GMS/Play Store so PIF can hook them.
2. `post-fs-data.sh` re-applies DenyList entries every boot and resets sensitive boot properties early; `service.sh` finishes late boot properties and compacts the property area.
3. `zygisk/*.so` + `classes.dex` inject PIF into GMS and Play Store (kept off DenyList on purpose).
4. `autopif4.sh` (Action button) pulls a current certified fingerprint into `custom.pif.prop`.

Deeper dive: [docs/HOW-IT-WORKS.md](docs/HOW-IT-WORKS.md).

## Project layout

```
module/   Magisk module payload (zip root when packaged)
assets/   Animated SVG logos + hero banner
docs/     Install, how-it-works, troubleshooting, FAQ
scripts/  build.sh (bash) and build.ps1 (Windows) packaging
.github/  Issue templates, PR template
```

Build the flashable zip yourself:

```sh
bash scripts/build.sh          # Linux / macOS / Termux
```

```powershell
pwsh scripts/build.ps1         # Windows
```

## Credits

- **PIF Fork** by [osm0sis](https://github.com/osm0sis) and chiteroman — fingerprint engine and Zygisk companion, GPL-3.0. See [`module/NOTICE`](module/NOTICE) and [`module/PIF-README.md`](module/PIF-README.md).
- WhatsApp glyph and Magisk mark are used for identification only; all trademarks belong to their owners.
- Module wrapper and docs: contributors of this repo.

## License

[GPL-3.0](LICENSE) — because it bundles PIF Fork components.
