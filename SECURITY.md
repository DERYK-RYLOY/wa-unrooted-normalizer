# Security policy

## Scope

This repository contains a Magisk module that runs with root on the user's own device. It modifies system properties at boot, manages Magisk DenyList entries, and bundles PIF Fork components (GPL-3.0).

## Reporting a vulnerability

Please **do not** open a public issue for security problems (for example a command-injection bug in the installer or helper scripts, or a way the module could expose data unexpectedly).

Instead:

1. Open a private report via **GitHub → Security → Report a vulnerability** on this repository, or
2. Contact the maintainer through GitHub.

Include:

- A short description and which script/file is affected
- Steps to reproduce on a test device (rooted emulator or spare device)
- Potential impact within the module's scope

We'll acknowledge as soon as possible and coordinate a fix and disclosure.

## Data handling

- The module does **not** collect, upload, or transmit personal data.
- Diagnostic scripts (`wa_doctor.sh`) only print local device state to your terminal; they do not send anything.
- Redact account info, phone numbers, and device serials before posting logs publicly.

## Third-party components

PIF Fork is included under GPL-3.0. Its security posture is maintained upstream by osm0sis/chiteroman; see `module/NOTICE` and `module/PIF-README.md`. If the issue is in PIF Fork itself, it may also need to be reported upstream.
