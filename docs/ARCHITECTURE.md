# Integration architecture

## Responsibility boundaries

- **Winlator** owns container configuration, guest launch orchestration, filesystem mounts, and process lifecycle.
- **Box64** owns x86_64-to-ARM64 translation and its own dynamic recompiler.
- **Wine** provides the Windows compatibility layer.
- **NLEE** is an optional policy and measurement layer. It must not replace any of the components above.

## Intended launch flow

1. Winlator resolves the selected container and existing Box64 preset.
2. The host adapter identifies the exact Box64 runtime version from the bundled binary.
3. NLEE validates that version and the requested policy.
4. If validation succeeds, NLEE returns only options audited for that exact Box64 build.
5. If the runtime is unknown, the JNI library cannot load, or validation fails, the adapter keeps the original Winlator environment unchanged.
6. The final environment is passed to the existing process launcher before Box64 starts.

## Integration constraints

- Do not mutate the environment of an already-running Box64 process.
- Do not overwrite explicit user/container environment values.
- Do not alter Wine versions or runtime payloads as part of CPU-policy integration.
- Do not assume Adreno/Turnip. GPU driver selection is device- and build-specific.
- Do not use root-only CPU frequency, scheduler, or affinity controls.
- Do not assume that Box64 options are stable across versions; inspect the pinned runtime source/build.

## Current implementation status

This repository is at the clean bootstrap stage. The host-side Winlator adapter and APK build are intentionally gated until the upstream source revision and its launcher integration points have been inspected and pinned. This avoids repeating unverified patches from the previous repository.

## Performance validation

A valid comparison must hold constant game, Wine/runtime, Box64 build, graphics driver, resolution, container settings, test duration, and thermal conditions. Run each configuration at least three times. Record average FPS, 1% low, frame-time P95, CPU time, memory, crashes, and thermal behavior. Do not claim an improvement when the difference is within measurement noise.
