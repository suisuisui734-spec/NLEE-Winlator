# Roadmap

- [x] Create a clean repository and document architecture.
- [ ] Pin and audit an official Winlator upstream revision and all required submodules.
- [x] Add a reproducible NLEE source preparation script (commit-pinned).
- [ ] Audit NLEE output against the exact bundled Box64 version and supported environment variables.
- [ ] Implement a minimal, fail-closed adapter at the Winlator guest launch boundary.
- [ ] Add host unit tests for mapping, fallback, user override preservation, and unknown versions.
- [ ] Build the Android arm64-v8a APK in CI.
- [ ] Inspect APK contents and publish CI artifacts.
- [ ] Install and test on the target Android device.
- [ ] Run controlled repeated benchmarks before making performance claims.

A completed CI compile is not equivalent to a device test or a measured FPS improvement.
