# How it works

This module combines three layers: **isolation**, **boot-state properties**, and **Play Integrity fingerprint (PIF Fork)**.

## 1. Isolation: Zygisk + DenyList

Magisk can hide its mounts and Zygisk injection from apps on its **DenyList** while DenyList is **enforced**.

- `customize.sh` sets `zygisk=1` in `magisk.db`, runs `magisk --denylist enable`, and adds `com.whatsapp` and `com.whatsapp.w4b`.
- `post-fs-data.sh` re-adds both packages on every boot, because `magisk --denylist add` only works for packages that are installed at that moment.
- `service.sh` watches for a WhatsApp install for the first 15 minutes after boot (5s → 10s → 15s backoff, then stops) so a fresh install gets picked up without waiting for a reboot.
- The Action button re-adds the entries too, for good measure.

Google Play Services (`com.google.android.gms`) and Play Store (`com.android.vending`) are deliberately **removed** from DenyList. PIF needs its Zygisk hook to load inside them; putting them on DenyList would block PIF's injection and break the fingerprint path. This keeps the DenyList WhatsApp-only *except* for that one exclusion, which is why the two Google packages are kept off it.

If you want to hide root from another app, add that app to DenyList yourself — the module won't do it for you.

## 2. Boot-state properties

Two scripts normalize properties that root detection and Play Integrity look at.

**`post-fs-data.sh` (early boot)**
- Samsung warranty bits → `0`
- Realme boot state → `green`
- OnePlus `ro.is_ever_orange` → `0`
- Every `ro*.build.tags` → `release-keys`
- Every `ro*.build.type` → `user`
- `ro.adb.secure` → `1`
- `ro.debuggable`, `ro.force.debuggable` → `0`
- `ro.secure` → `1`
- `ro.boot.verifiedbooterror` and `ro.boot.verifyerrorpart` deleted (unless `skipdelprop` exists)
- `ro.boot.veritymode.managed` → `yes`

**`service.sh` (after `sys.boot_completed`)**
- Recovery-mode boot indicators → `unknown`
- `ro.boot.selinux` → `enforcing`; `ro.build.selinux` deleted
- If SELinux is permissive at `/sys/fs/selinux/enforce`, lock down the file modes
- `ro.secureboot.lockstate` → `locked`
- `ro.boot.flash.locked` → `1`
- `ro.boot.realme.lockstate` → `1`
- `ro.boot.vbmeta.device_state` → `locked`
- `vendor.boot.verifiedbootstate`, `ro.boot.verifiedbootstate` → `green`
- `ro.boot.veritymode` → `enforcing`
- `vendor.boot.vbmeta.device_state` → `locked`
- `sys.oem_unlock_allowed` → `0`
- `resetprop --compact` to reduce the property area footprint so modifications are less obvious

`resetprop_if_diff` only writes when the current value differs, and `resetprop_if_match` only writes on a specific match, so the scripts don't fight OEM values that are already correct.

## 3. PIF Fork v19

PIF Fork is the fingerprint engine bundled in `module/`:

| File | Role |
| --- | --- |
| `classes.dex` | Zygisk companion module (injects into GMS and Play Store) |
| `zygisk/arm64-v8a.so`, `zygisk/armeabi-v7a.so` | Native Zygisk binaries |
| `custom.pif.prop` | Active fingerprint config (preserved across upgrades) |
| `example.pif.prop` | Template and reference for all options |
| `autopif4.sh` | Downloads a current certified fingerprint; called by `action.sh` |
| `killpi.sh` | Stops/unloads the GMS integrity process so PIF reloads |
| `common_func.sh`, `common_setup.sh` | Shared PIF helpers and boot-time setup |
| `app_replace_list.txt` | App-replacement hide list used by PIF's whiteout mechanism |
| `migrate.sh` | Migrates older `custom.pif.json` layouts |
| `PIF-README.md`, `NOTICE`, `LICENSE` | Upstream docs and GPL-3.0 license |

Fingerprint refresh: tapping **Action** runs `autopif4.sh -s`, then `killpi.sh`, then prints the result. If the refresh fails, the current `custom.pif.prop` stays in place.

## Installer flow

`customize.sh`:
1. Restores any previously customized files (`custom.*`, skip flags, `system/`).
2. Runs PIF's `common_func.sh` + `common_setup.sh` (handles app replacements, whiteouts).
3. Runs `migrate.sh` if `custom.pif.json` is in an old format.
4. Cleans up legacy `pif.json` / `pif.prop` copies from GMS data.
5. Applies the WhatsApp profile (Zygisk, DenyList, Google exclusions) and writes `setup.log`.

`uninstall.sh` is where PIF Fork appends `resetprop` restore lines during install, so persisted properties are put back when the module is removed.

## What this module deliberately does not do

- It does not remove, disable, or modify other modules.
- It does not restore or change apps hidden by other modules.
- It does not uninstall Magisk or relock the bootloader.
- It does not collect or transmit any data.
