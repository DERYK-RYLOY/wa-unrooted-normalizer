# FAQ

### Will this unroot my phone?

No. It never touches Magisk installation, the boot image, or your bootloader. Root stays exactly as you set it up.

### Does it affect my other modules or apps they hide?

No. It only manages its own files and its own DenyList entries. Other modules and the apps they hide are left alone.

### Does it work with WhatsApp Business?

Yes. Both `com.whatsapp` and `com.whatsapp.w4b` are handled.

### Can it guarantee Play Integrity STRONG on Android 13+?

No, and nobody should promise that. Hardware-backed verdicts need a valid keybox at the platform level. PIF Fork can pass basic/device verdicts on many setups and raises compatibility a lot, but an unlocked bootloader on a hardware-backed device may still fail strong integrity. That's a hardware/Google limitation, not a module bug.

### Is it safe to update WhatsApp from the Play Store?

Yes. WhatsApp updates keep the same package name, so the DenyList entry carries over.

### WhatsApp shows "you are using a modified version" or a root warning after I log in

Try the steps in [TROUBLESHOOTING.md](TROUBLESHOOTING.md): reboot, check DenyList is enforced, clear cache, refresh the fingerprint via Action. Make sure it's the official Play Store build (not a clone, modded APK, or GBWhatsApp-style clone — those use different package names).

### Will WhatsApp notifications be delayed?

If play services are installed and enabled, WhatsApp uses them for push as normal. If you've debloated or removed Google Play Services, WhatsApp can't use FCM and some background notifications may be delayed until you open the app — that's Google's push dependency, not root hiding.

### Does it collect data or phone home?

No. The only network call is when **you** tap the Action button, which runs `autopif4.sh` to download a fingerprint; that's the same upstream PIF script.

### Does it work on Android 9 or older?

The Zygisk path targets Android 10+. For older devices there's a scripts-only mode (see [INSTALL.md](INSTALL.md#scripts-only-mode-older-devices-android-10)) that enables property spoofing without Zygisk.

### Which Magisk versions are supported?

Magisk 27.0 or newer. Zygisk must be supported by your device (ARM64/ARM32, stock-ish kernel).

### Why are Play Services and Play Store not on the DenyList?

Because PIF's Zygisk hook has to load inside them. Putting them on DenyList would block PIF and break the fingerprint path. WhatsApp is the only package the module actively hides.

### I removed the module — is everything reverted?

The module's files and DenyList entries go away on reboot. Properties that PIF persisted are restored through `uninstall.sh` (PIF writes restore lines during install). Your root and other modules are untouched.

### Will this get my WhatsApp account banned?

Rooting is your choice and WhatsApp's policy is theirs. Hiding root reduces the chance of a "modified client" flag, but this module only hides Magisk/Zygisk and normalizes boot props. It does not patch WhatsApp or modify its app files.

### The module is GPL-3.0 — can I fork it?

Yes. It bundles PIF Fork, so derivative distributions must remain GPL-3.0 with the license and notices kept. See [CONTRIBUTING.md](CONTRIBUTING.md).
