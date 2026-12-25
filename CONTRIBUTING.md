# Contributing

Thanks for helping improve WhatsApp Unrooted Normalizer.

## Ground rules

- **Keep it honest.** No claims of guaranteed Play Integrity strong or universal undetectability.
- **Keep root untouched.** The module must never uninstall Magisk, relock a bootloader, or modify other modules or apps hidden by them.
- **Keep it GPL-3.0.** It bundles PIF Fork, so the license stays GPL-3.0 and the notices in `module/NOTICE` and `module/PIF-README.md` stay.
- **No personal data.** Don't include phone numbers, serials, local paths, or device backups in commits, issues, or logs.

## Repo layout

- `module/` — the flashable payload. Files here go to the **zip root**.
- `assets/` — animated SVGs (`hero.svg`, `logo-whatsapp.svg`, `logo-magisk.svg`).
- `docs/` — install, how-it-works, troubleshooting, FAQ.
- `scripts/` — packaging scripts (`build.sh`, `build.ps1`).
- `.github/` — issue templates and release workflow.

## Making changes

1. Fork and clone the repo.
2. Edit files in `module/` (or `docs/`, etc.).
3. Build the zip to test:
   ```sh
   bash scripts/build.sh
   # or on Windows
   pwsh scripts/build.ps1
   ```
4. Flash the built zip from `dist/` on a test device or emulator with Magisk 27+.
5. Run the doctor and confirm no `[WARN]` lines for the paths you touched.
6. Open a pull request using the template. Describe what changed and how you tested it.

## Shell scripts

- Keep scripts POSIX `sh` compatible (they run under Magisk's busybox/ash).
- Use `set -e` carefully — Magisk's installer environment has quirks; prefer explicit error handling like the existing scripts.
- Test syntax with `sh -n` before submitting.

## Updating PIF Fork

PIF Fork is an upstream component. If you bump it, update:

- `module/classes.dex`, `module/zygisk/*.so`, `module/*.sh` (upstream scripts), `module/NOTICE`, `module/PIF-README.md`, `module/LICENSE`
- `module/module.prop` version/description
- `CHANGELOG.md` and `scripts/build.*` output name if the version changes

## Issues

Use the provided issue templates. Always include:

- Device model, Android version, Magisk version
- `wa_doctor.sh` output (redact personal info)
- What you expected vs. what happened
