# Roadmap

- [x] Create a clean repository and document the hybrid architecture.
- [x] Pin and audit the official Winlator root and required submodule revisions.
- [x] Pin the NLEE-Engine source revision.
- [x] Audit NLEE output against the pinned Box64 0.4.4 schema.
- [x] Identify the exact guest launch boundary and environment merge order.
- [x] Add an opt-in Java/JNI integration patcher with fail-open version validation.
- [x] Preserve per-container/user environment overrides by applying NLEE before the final user environment merge.
- [x] Add an ARM64 APK workflow and APK JNI-library verification.
- [ ] Run the end-to-end APK workflow and fix any build failures.
- [ ] Add automated tests for launch fallback and user override precedence.
- [ ] Install and smoke-test on the target Android device.
- [ ] Run controlled repeated benchmarks before making performance claims.

A successful compile is not equivalent to a device test or a measured FPS improvement.
