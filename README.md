# NLEE-Winlator

This repository currently builds a clean, pinned upstream Winlator APK for ARM64.

## Current status

- No experimental NLEE runtime manager, package installer, ELF diagnostics, or Box64 environment overrides are injected into the APK.
- Upstream Winlator and its Box64/Wine runtimes remain unchanged.
- APK build workflow: `.github/workflows/winlator-apk.yml`.
- Upstream source pins are documented in `docs/UPSTREAM-INTEGRATION.md`.

NLEE performance changes will only be reintroduced after the exact Box64 options or native code changes are validated with repeatable A/B benchmarks on real Android hardware. A successful build alone is not evidence of faster game performance.
