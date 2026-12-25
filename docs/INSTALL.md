# Install guide

## Before you start

- **Magisk 27.0 or newer** installed and working (`adb shell su -c magisk -v` shows a version).
- **Android 10+**, ARM64 or ARM32 device.
- WhatsApp installed from the Play Store (or WhatsApp Business).
- A backup of anything you care about. Root modules modify system properties and `/data/adb`; you should always know how to recover with a boot image if something goes wrong.

## Step 1 — Download

Get `WA-Unrooted-Normalizer-v1.1.0.zip` from the [releases page](https://github.com/DERYK-RYLOY/wa-unrooted-normalizer/releases/latest).

Verify the SHA-256 if you want to be sure the download is intact (hash is posted on the release page and in the terminal output of the build script):

```sh
sha256sum WA-Unrooted-Normalizer-v1.1.0.zip
```

> Do **not** unzip and re-zip this module on Windows or macOS before flashing. Magisk expects `META-INF/` and `module.prop` at the **zip root**. If you need to rebuild it, use `scripts/build.sh` or `scripts/build.ps1`.

## Step 2 — Flash in Magisk

1. Open **Magisk**.
2. Go to **Modules → Install from storage**.
3. Select the downloaded zip.
4. Watch the install log for:

   ```
   - Applying WA Unrooted profile
     + Zygisk switch enabled
     + DenyList enforcement enabled
     + com.whatsapp added to DenyList
     + GMS and Play Store excluded from DenyList (PIF injection)
     + Other modules and your debloat are left untouched
   - WA Unrooted Normalizer installed
   ```

5. **Reboot** when prompted. A reboot is required for Zygisk and the boot-state properties to take effect.

If the install log shows `com.whatsapp will be added automatically once installed`, that's fine — either install WhatsApp and reboot, or leave the phone on for up to 15 minutes after boot and the background watcher adds it.

## Step 3 — Open WhatsApp

Open WhatsApp normally from the launcher. It should no longer see Magisk mounts or Zygisk injection.

If WhatsApp was already logged in, you don't need to log in again. If you are setting up a fresh phone, complete the normal login flow.

## Step 4 — Refresh the fingerprint (recommended)

1. Open **Magisk → Modules**.
2. Expand **WhatsApp Unrooted Normalizer** and tap the **Action** button (the ⚡ / play-style button).
3. Magisk runs `autopif4.sh` to download a current fingerprint, then restarts GMS.
4. Wait for `WA Unrooted Normalizer: fingerprint refreshed. Re-check WhatsApp.`

This step needs an internet connection. If it fails, your existing `custom.pif.prop` is kept and WhatsApp keeps working.

## Step 5 — Run the doctor

In a root shell (Termux, `adb shell`, or any terminal app with `su`):

```sh
su -c sh /data/adb/modules/wa_unrooted/wa_doctor.sh
```

Expected healthy output includes:

```
  [ OK ] Zygisk enabled in magisk.db
  [ OK ] DenyList enforced
  [ OK ] Zygisk native bridge active
  [ OK ] com.whatsapp is on DenyList
  [ OK ] custom.pif.prop present
  ...
Done.
```

If any line says `[WARN]`, see [TROUBLESHOOTING.md](TROUBLESHOOTING.md).

## Upgrading

Flash the newer zip over the existing module in Magisk. The installer preserves:

- your `custom.pif.prop` / `custom.pif.json`
- `skipdelprop`, `skipmatchdevice`, `skippersistprop`
- `uninstall.sh` restore commands
- `system/` app-replacement files, if any

Reboot after upgrading.

## Uninstall

**Magisk → Modules → WhatsApp Unrooted Normalizer → Remove**, then reboot.

Uninstalling removes the module's files and its DenyList entries for WhatsApp are cleared. It does **not** touch your other modules, your debloat, or your root. Magisk itself stays installed.

## Scripts-only mode (older devices, Android <10)

If you need property spoofing without Zygisk (e.g. Android 9 or devices where Zygisk doesn't run), create the marker file before installing:

```sh
su -c 'mkdir -p /data/adb/modules/wa_unrooted && touch /data/adb/modules/wa_unrooted/scripts-only-mode'
```

Then install the zip. The installer drops the Zygisk components and runs only the property scripts. Most people on Android 10+ don't need this.
