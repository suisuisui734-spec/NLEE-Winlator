## Runtime Manager dependency report

- [x] Add a dedicated Box64 dependency-resolution action to Runtime Manager.
- [x] Display resolved, missing, incompatible, and unsafe dependency entries.
- [x] Display PT_INTERP status and explicitly label the result as static package-level analysis.
- [x] Keep Android linker namespace, symbol-version, SELinux, and actual launch checks out of the readiness claim.
- [x] Keep runtime execution and container mutation disabled.
- [ ] Build and validate the integrated APK with the updated Engine pin.
- [ ] Perform controlled device diagnostics before any alternate Box64 execution is considered.

## Guest PT_INTERP path resolution and CI correction

- [x] Resolve absolute ELF PT_INTERP paths against the runtime package root first.
- [x] Reject empty, dot, dot-dot, and backslash path segments.
- [x] Permit external host interpreters only beneath explicitly approved roots.
- [x] Add tests for package-rooted interpreter resolution, unapproved external interpreters, and traversal rejection.
- [x] Correct the dynamic ELF test fixture to write actual NUL string-table separators.
- [x] Dedicated Maven preflight suite: 56 tests passed, 0 failures on commit `6005178`.
- [x] ARM64 JNI CI passed on the pinned Engine revision.
- [ ] Complete the Winlator APK integration build with this revision.
- [ ] Perform device-level linker/SELinux and actual process-launch validation before enabling alternate Box64.

## ELF interpreter compatibility hardening

- [x] Permit a PT_INTERP loader only when it is inside the runtime package or under an explicitly approved system root.
- [x] Reject unapproved external interpreters and symlinked interpreter paths.
- [x] Add JVM fixtures for package-contained and unapproved ELF interpreters.
- [x] Fix Android diagnostic output formatting and display PT_INTERP plus declared DT_NEEDED libraries.
- [x] Explicitly label DT_NEEDED entries as unverified rather than claiming Android linker namespace resolution.
- [x] Preserve the execution-preflight and ELF metadata classes in the APK shrinker rules.
- [ ] Validate actual Android linker namespace behavior on-device; static ELF checks are not sufficient to authorize launch.

## Android runtime execution preflight

- [x] Add a read-only check for app-private runtime path containment and symlink rejection.
- [x] Check executable mode bits and directory traversal permissions.
- [x] Parse Android mountinfo and block a runtime on a matching `noexec` mount.
- [x] Report the ELF interpreter without executing the binary.
- [x] Expose the check in the runtime package manager for an installed Box64 package.
- [x] Run JVM compatibility tests before the ARM64 APK build in CI.
- [ ] Validate on a real Android device; SELinux and actual process execution are not proven by static checks.
- [ ] Do not connect alternate Box64 to live game launch until device tests and dynamic-linker validation pass.

## Launch boundary safeguards

- [x] Add integration-time assertions that NLEE environment policy follows the Winlator Box64 preset.
- [x] Assert per-container/user environment overrides remain later than NLEE policy and before process execution.
- [x] Assert the dry-run Box64 runtime resolver is not called by the live launcher.
- [ ] Validate these assertions against the pinned upstream source in GitHub Actions.
- [ ] Only consider runtime execution after Android app-private executable and dynamic-linker behavior are tested on-device.

# Roadmap

- [x] Create a clean repository and document the hybrid architecture.
- [x] Pin and audit the official Winlator root and required submodule revisions.
- [x] Pin the NLEE-Engine source revision.
- [x] Audit NLEE output against the pinned Box64 0.4.4 schema.
- [x] Identify the exact guest launch boundary and environment merge order.
- [x] Add an opt-in Java/JNI integration patcher with fail-open version validation.
- [x] Preserve per-container/user environment overrides by applying NLEE before the final user environment merge.
- [x] Add an ARM64 APK workflow and APK JNI-library verification.
- [x] Complete the first end-to-end ARM64 debug APK build and verify lib/arm64-v8a/libnlee_jni.so is packaged.
- [ ] Add automated integration tests for launch fallback and user override precedence.
- [x] Implement the NLEE Runtime Catalog metadata API and compatibility validator.
- [x] Add a read-only per-container runtime inventory panel for detected Box64, Wine, glibc, DXVK, and VKD3D.
- [x] Add read-only SHA-256 and TAR.ZST structure verification for optional runtime packages.
- [x] Add an isolated staged TAR.ZST installer prototype with SHA-256 snapshot verification, path/link rejection, storage checks, and atomic active-pointer update.
- [x] Add engine APIs to enumerate installed runtime versions, read the active version, and atomically select an installed version (package-store only).
- [x] Add a Runtime Manager dialog with manual .tar.zst selection, SHA-256 verification through the installer, component/version/ABI/dependency metadata, installed-version listing, and package-store version activation.
- [ ] Add an explicit rollback confirmation/history UI and expose package-store state without implying it changes existing Winlator containers.
- [x] Extend native archive policy to reject file/directory path-tree conflicts and add tests for parent-file collisions, case-insensitive tree conflicts, control characters, aggregate expansion limits, and invalid zero limits.
- [x] Harden Android TAR.ZST verification against file/directory ancestor conflicts in either archive order and enforce the path limit in UTF-8 bytes.
- [x] Extract Android TAR path/tree validation into a dependency-free Java policy and add host regression tests for traversal, malformed paths, duplicate/case collisions, file/directory ancestor conflicts, and UTF-8 path length.
- [x] Add Maven-hosted compressed TAR.ZST verifier fixtures for valid archives, digest mismatch, truncated Zstandard data, symbolic/hard links, traversal, duplicate/case-colliding paths, and file/directory ancestor conflicts.
- [x] Add injectable runtime publication boundary and JVM failure-injection tests for publication failure, activation failure, preservation of the old active pointer, and cleanup of an unpublished version.\n- [x] Add a shared overflow-safe storage/expansion budget policy and JVM boundary tests for free-space reserve, exact expansion limits, negative values, and integer-overflow cases.
- [x] Extract safe staging-directory creation into an injectable policy and add JVM tests for symlinked parents, root escape, and interrupted directory creation.
- [x] Add startup recovery for stale installer-owned snapshots, staging directories, and temporary activation records; preserve active pointers, installed versions, recent artifacts, and unknown directories. Add JVM regression tests.
- [ ] Add filesystem/storage adapter tests for low storage, symlinked parents, interrupted extraction, and device-level atomic rename behavior.
- [x] Harden package snapshot staging with compressed-size and free-space checks; reject symlinked dependency pointers and targets.
- [ ] Add publisher signature verification where upstream signing metadata is available; SHA-256 alone does not authenticate the publisher.
- [x] Add container-scoped Box64 version preference storage and validation with safe fallback to Winlator default; preference is persisted per container but not yet used to execute a separate Box64 binary.
- [x] Add Box64 package layout inspection and reject installation unless `usr/local/bin/box64` is a readable/executable ELF64 little-endian AArch64 binary with no symlinked path components.\n- [x] Parse bounded ELF64 program/dynamic tables and report `PT_INTERP`, `DT_NEEDED`, `DT_RPATH`, and `DT_RUNPATH` metadata; this is inspection only and does not launch Box64.\n- [x] Add a conservative static dependency preflight that checks transitive `DT_NEEDED` libraries, ELF64/AArch64 ABI, package-contained search paths, and explicitly approved system interpreter roots. It does not load or execute the candidate.
- [x] Add a read-only per-container Box64 launch preflight that checks installed selection, package layout, and static ELF dependencies; every failed check falls back to the Winlator default.
- [ ] Wire validated Box64 selection into the launch path only after Android execution-path and environment precedence tests pass.
- [ ] Add Wine/glibc runtime profiles with isolated container data.
- [ ] Install and smoke-test on the target Android device.
- [ ] Run controlled repeated benchmarks before making performance claims.

A successful compile is not equivalent to a device test or a measured FPS improvement.
