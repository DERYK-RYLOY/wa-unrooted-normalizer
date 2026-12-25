# Changelog

All notable changes to WhatsApp Unrooted Normalizer.

## [v1.1.0] — 2026-12-25

First public release.

### Added
- Public repository with install docs, how-it-works, troubleshooting, and FAQ.
- Animated transparent SVG logos for WhatsApp and Magisk, plus a hero banner.
- `wa_doctor.sh` diagnostics script (module state, Zygisk/DenyList, WhatsApp packages, boot props, PIF log).
- Packaging scripts: `scripts/build.sh` (bash) and `scripts/build.ps1` (Windows).
- Release workflow, issue templates, security policy, contributing guide.
- Boot watcher that adds WhatsApp to DenyList if installed up to 15 minutes after boot.

### Changed
- Bumped bundled **PIF Fork to v19**; `versionCode` 11000.
- Module author/description generalized for public use; no device-specific references.
- `customize.sh` and `wa_doctor.sh` rewritten generically; leaves other modules and debloat untouched.
- `uninstall.sh` reduced to the stub that PIF appends property restore lines to.
- Module renamed for public release as **WhatsApp Unrooted Normalizer** (`id=wa_unrooted`).

### Fixed
- None in public tracking (initial release).

## [v1.0.3] — private

- Final pre-release build for testing; verified WhatsApp working on a rooted Android 13 device.
- Removed backup directory handling; restored device-agnostic install flow.

## [v1.0.2] — private

- DenyList now targets WhatsApp only; Google apps left to the user's own debloat.
- PIF includes `custom.pif.prop` fingerprint refresh via Action button.

## [v1.0.1] — private

- Zygisk + DenyList enforcement automated in `customize.sh`.
- Added `wa_doctor.sh` checks for boot properties.

## [v1.0.0] — private

- Initial module: Zygisk+DenyList isolation, boot-state property spoofing, PIF Fork integration.
