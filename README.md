# NLEE-Winlator

Android ARM64 integration project combining the official Winlator source with the separate NativeLike Execution Engine (NLEE).

> **Status: integration patch and APK workflow committed; end-to-end build is pending.** No APK build, device test, or FPS uplift is claimed until CI and device validation succeed.

## Goals

- Keep Winlator, Wine, and Box64 as the execution stack.
- Add NLEE as an optional policy layer at the Box64 launch boundary.
- Target Android `arm64-v8a`.
- Preserve Winlator's original environment as the fail-safe fallback.
- Preserve per-container/user environment overrides.
- Avoid undocumented Box64 options and privileged Android tuning.

## Architecture

```text
Winlator container and launcher
          |
          v
Existing Box64 preset environment
          |
          +---- NLEE policy (optional, disabled by default)
          |
          v
User/container environment overrides
          |
          v
Process launcher -> Box64 -> Wine -> Windows application
```

NLEE does not replace Box64, Wine, or Winlator's filesystem/runtime.

## Source repositories

- NLEE engine: https://github.com/suisuisui734-spec/NLEE-Engine
- Official Winlator upstream: https://github.com/brunodev85/winlator

Exact source commits, submodule pins, launch integration point, and compatibility rules are documented in [UPSTREAM-INTEGRATION.md](docs/UPSTREAM-INTEGRATION.md).

## Build

GitHub Actions workflow: `.github/workflows/winlator-apk.yml`

The workflow:
1. Checks out pinned Winlator root and submodule revisions.
2. Checks out the pinned NLEE-Engine revision.
3. Applies the integration patch using `scripts/integrate-winlator.sh`.
4. Builds the ARM64 debug APK.
5. Verifies `lib/arm64-v8a/libnlee_jni.so` is packaged.
6. Uploads the APK as a workflow artifact.

The existing [NLEE validation workflow](.github/workflows/nlee-validation.yml) separately runs host tests and an Android JNI compile.

## Compatibility and safety

The current NLEE native controller accepts exactly Box64 `0.4.4`. If another version is installed, the JNI library is unavailable, or validation fails, NLEE adds nothing and Winlator retains its normal environment. NLEE is opt-in and disabled by default.

## Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Roadmap](docs/ROADMAP.md)
- [Pinned upstream integration](docs/UPSTREAM-INTEGRATION.md)

## Performance policy

No performance improvement is assumed. Any claim requires repeated controlled benchmarks on the target device, comparing the same game, runtime, graphics driver, resolution, settings, duration, and thermal conditions. Record average FPS, 1% low, frame-time P95, CPU/RAM use, crashes, and thermals.
