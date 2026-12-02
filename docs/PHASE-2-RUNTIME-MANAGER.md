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

## Implemented in the engine

The NLEE-Engine now contains a read-only C++ runtime metadata validator:

- `nlee-core/include/nlee/runtime_catalog.h`
- `nlee-core/src/runtime_catalog.cpp`
- `tests/runtime_catalog_test.cpp`

It validates the known component IDs, version-token syntax, SHA-256 syntax, package ABI, duplicate components, dependency presence, and the currently audited Box64 version gate (0.4.4). The host CMake test suite passed for this implementation. The Android integration script also includes the catalog source in `nlee_core`.

The inventory classifier is also read-only: platform code must still discover actual container runtimes and pass trusted metadata into it. This is not yet a package downloader, archive extractor, runtime inventory UI, or installer. The SHA-256 value is validated as metadata here; actual package bytes must still be hashed before any future installation. Signature verification, archive traversal protection, staging, activation, and rollback remain mandatory before installation is enabled.

## Current implementation status

- [x] Runtime metadata model and validator.
- [x] Host unit tests for version, digest, ABI, dependency, duplicate, and Box64 gate checks.
- [x] Add runtime catalog source to Android NLEE core build.
- [x] Read-only runtime discovery adapter for Box64, selected Wine, glibc presence, DXVK, and VKD3D.
- [x] Wire discovery results into a read-only runtime inventory panel in Winlator Settings; select a container to inspect detected component status and refresh the scan.
- [ ] Runtime activation/selection controls for alternate installed versions (deferred until compatibility validation and safe activation exist).
- [ ] Verified external runtime installation and rollback.


## Runtime inventory implementation

The engine now exposes a read-only inventory classifier:

- `nlee-core/include/nlee/runtime_inventory.h`
- `nlee-core/src/runtime_inventory.cpp`
- `tests/runtime_inventory_test.cpp`

The classifier distinguishes available, installed, selected, incompatible, and invalid entries. It validates metadata and ABI before allowing an installed package to satisfy another runtime's dependency. It does not scan Winlator directories itself; the Android adapter and UI are the next implementation step. The module is included in the Android CMake integration source list.


## Runtime inventory UI — implementation update

The integration patch now adds a read-only inventory panel to Winlator Settings. It lists the existing containers, scans the selected container on selection or refresh, and reports the detected Box64, Wine, glibc, DXVK, and VKD3D status, version when reliably known, and a short diagnostic. The panel does not download, extract, activate, or replace runtimes. Unknown versions remain explicitly marked as unknown; the UI does not infer versions from filenames or DLL presence.

The APK workflow is running for this UI integration. The screen is considered build-validated only after the workflow completes successfully. Device rendering and actual runtime detection still require a physical-device smoke test.


## Phase 3 — Optional runtime package verification foundation

The NLEE Engine now includes a read-only package verification layer for optional `.tar.zst` packages:

- `NleeRuntimePackageVerifier` hashes the actual compressed package bytes with SHA-256 and compares the result with the expected digest before parsing the archive.
- The TAR.ZST inspection rejects absolute paths, parent traversal, malformed separators, duplicate/case-colliding paths, symbolic links, hard links, special filesystem entries, excessive entry counts, oversized files, and excessive expanded size.
- The portable C++ archive policy API mirrors the path, link, duplicate, and size constraints and has host unit tests.
- The Android integration copies the verifier into Winlator and compiles the portable archive policy into `libnlee_jni`'s core dependency.

This is **verification only**. It does not download packages, extract them, select a runtime, or modify a container. The next implementation step is a staging installer that extracts into a fresh isolated directory, validates the resulting tree, and only then activates it atomically while preserving the previous runtime for rollback. Do not use the existing general-purpose `TarCompressorUtils.extract` for untrusted runtime archives: it currently writes entries directly and creates symlinks without these preflight checks.

Default archive limits currently are 200,000 entries, 16 GiB per entry, and 64 GiB total expanded size. These are defensive upper bounds, not estimates of required free storage. A later installer must independently check available storage and avoid touching the active runtime until staging succeeds.
