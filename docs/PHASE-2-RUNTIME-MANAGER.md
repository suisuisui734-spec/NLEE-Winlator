# Phase 2 — NLEE Runtime Manager Foundation

## Objective

Build a runtime management layer around the existing Winlator components. NLEE will manage discovery, compatibility checks, installation metadata, and selection. It will not reimplement Wine, Box64, glibc, DXVK, VKD3D, or GPU drivers.

## Scope of this phase

1. Define a versioned runtime manifest format.
2. Inventory the runtime already selected by a container.
3. Validate component compatibility before a profile can be selected.
4. Keep the current Winlator runtime as the fallback.
5. Keep optional runtime payloads outside the base APK so the APK does not grow with every runtime release.

This phase starts with a read-only catalog and validator. Download/install actions are deliberately separate and will not be enabled until checksum/signature verification, storage checks, safe extraction, and rollback are implemented.

## Component model

Each runtime entry has:
- stable component ID: `box64`, `wine`, `glibc`, `dxvk`, `vkd3d`, or `graphics-driver`
- upstream project and exact version
- Android ABI / guest architecture constraints
- supported Winlator base revision range
- dependencies and conflicts
- payload format and expected install destination
- SHA-256 digest and, where available, publisher signature
- lifecycle state: available, installed, selected, incompatible, or invalid

Never infer compatibility from a version number alone.

## Initial compatibility policy

- Box64 NLEE policy remains gated to the exact audited Box64 version 0.4.4.
- Other Box64 versions pass through unchanged until separately audited and tested.
- Wine and glibc are paired runtime components; do not mix arbitrary builds.
- DXVK and VKD3D must be selected against the container's Wine and Vulkan capabilities.
- GPU driver choices must be device-family aware. Turnip is not a generic Mali driver.
- Existing container/user environment variables take precedence over NLEE additions.
- Any catalog, JNI, or validation failure must preserve the original Winlator launch path.

## Installation safety requirements

Before enabling installation:
1. Require an explicit user-selected package.
2. Verify SHA-256 before extraction.
3. Verify publisher signature when the upstream provides one.
4. Reject path traversal, symlinks escaping the destination, and unexpected archive roots.
5. Extract into a staging directory, then atomically activate.
6. Preserve the previous runtime and support rollback.
7. Never overwrite user container data.
8. Report storage requirements and leave the base APK payload unchanged.

## Validation gates

- Unit tests for manifest parsing, duplicate IDs, missing fields, invalid hashes, ABI mismatch, dependency mismatch, and version constraints.
- Integration tests proving unsupported Box64 versions return no NLEE overrides.
- Integration tests proving per-container/user variables override NLEE variables.
- APK inspection proving only the bridge/core are bundled; optional runtime archives remain external.
- Device smoke test before any performance claim.
- Repeated A/B benchmarks with identical game, container, resolution, graphics settings, and thermal conditions.

## Current baseline

The first ARM64 debug APK build completed successfully on 2026-12-02. The workflow verified that `lib/arm64-v8a/libnlee_jni.so` is present and uploaded the debug APK artifact. This does not yet prove runtime installation, successful game launch, or a performance improvement on a physical device.
