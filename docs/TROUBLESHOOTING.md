# Troubleshooting

Run the doctor first — it tells you most of what you need:

```sh
su -c sh /data/adb/modules/wa_unrooted/wa_doctor.sh
```

## WhatsApp still says it can't run on a rooted phone

1. **Reboot.** Zygisk and boot-mode property changes only apply on boot. Check the doctor shows `Zygisk native bridge active`.
2. Confirm the doctor says `com.whatsapp is on DenyList`. If not:
   ```sh
   su -c 'magisk --denylist add com.whatsapp'
   ```
   then force-stop WhatsApp and reopen it.
3. Confirm DenyList is **enforced**, not just configured:
   ```sh
   su -c 'magisk --denylist status'   # must print "DenyList is enforced"
   ```
4. Make sure you're opening the official Play Store WhatsApp, not a cloned/dual app, a patched APK, or a modified clone. Clones have different package names (often `com.whatsapp.clone...`) and aren't on the DenyList.
5. Clear WhatsApp cache (Settings → Apps → WhatsApp → Storage → Clear cache), then reopen. Do not clear data unless you've backed up your chats.

## "Please install Magisk" or root not detected

The module is working, but Zygisk isn't. Check:

```sh
su -c 'getprop ro.dalvik.vm.native.bridge; pidof zygiskd64; magisk -v'
```

- `ro.dalvik.vm.native.bridge` should mention `zygisk` (on 64-bit devices, `zygiskd64` should be running).
- If not, open **Magisk → Settings → Zygisk** and enable it manually, then reboot.
- On devices without Zygisk support (very old kernels or 32-bit-only setups), use scripts-only mode — see [INSTALL.md](INSTALL.md#scripts-only-mode-older-devices-android-10). The property spoofing still runs, but injection-based hiding is skipped.

## Play Integrity fails / WhatsApp still detects modification after login

Hardware-backed Play Integrity is a platform-level check. What you can do:

1. Tap the **Action** button in Magisk's module card to refresh the fingerprint.
2. Check the PIF log:
   ```sh
   su -c 'logcat -d -s PIF | tail -n 40'
   ```
   If it says no JSON/prop config loaded, confirm `/data/adb/modules/wa_unrooted/custom.pif.prop` exists (the doctor checks this).
3. Some ROMs/Android 13+ devices require a valid keybox for `MEETS_STRONG_INTEGRITY`; without one, no Magisk module can fake it. Basic and device verdicts usually still pass.
4. If GMS is missing or frozen on your phone (e.g. you debloated Google apps), PIF can't help — its hook lives inside GMS. WhatsApp itself can still work without GMS; some notifications may be delayed.

## Action button does nothing or says refresh failed

- It needs internet access. Check connectivity and tap again.
- If it fails repeatedly, the URL used by `autopif4.sh` may be blocked on your network or the upstream source may be temporarily unreachable. The existing fingerprint stays active.
- Run it manually to see the full output:
  ```sh
  su -c 'sh /data/adb/modules/wa_unrooted/autopif4.sh'
  ```

## WhatsApp was installed after the module

- The boot watcher in `service.sh` adds it within 15 minutes of boot. You can also just reboot.
- Or add it manually:
  ```sh
  su -c 'magisk --denylist add com.whatsapp'
  ```

## Banking or other apps still detect root

That's expected — this module only isolates WhatsApp and PIF's Google packages. Add other apps to Magisk's DenyList manually if you want the same treatment for them.

## Module shows "disabled" or "remove on next boot"

You disabled it or removed it in Magisk. Re-enable / reinstall the zip.

## Boot loop after install

This module only changes properties and DenyList entries, so a boot loop is very unlikely. If it happens:

1. Boot into recovery or use safe mode (Magisk's volume-down key combo during boot: press Vol Down when the boot animation starts, or use a Magisk boot image).
2. From a root shell / ADB, disable the module:
   ```sh
   su -c 'touch /data/adb/modules/wa_unrooted/disable'
   ```
3. Reboot. Then inspect `logcat` for PIF or property errors before re-enabling.

To remove completely: `rm -rf /data/adb/modules/wa_unrooted` from a root shell, then reboot.

## Collecting logs for a bug report

```sh
su -c 'sh /data/adb/modules/wa_unrooted/wa_doctor.sh' > /sdcard/doctor.txt
su -c 'logcat -d -s PIF WA_Unrooted' > /sdcard/pif-log.txt
```

Attach both to a GitHub issue, and redact anything personal (phone numbers, account IDs, serial numbers) first.

## FAQ

More answers in [FAQ.md](FAQ.md).
