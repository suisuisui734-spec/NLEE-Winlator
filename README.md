# NLEE-Winlator

Clean Android ARM64 integration project for the NativeLike Execution Engine (NLEE) and official Winlator source.

> **Status: bootstrap and validation.** This repository currently prepares NLEE source and validates its native core/JNI build. It does not yet produce a Winlator APK and makes no FPS-improvement claims.

## Goals

- Keep Winlator, Wine, and Box64 as the execution stack.
- Add NLEE as an optional policy/measurement layer at the Box64 launch boundary.
- Target Android `arm64-v8a` first.
- Preserve Winlator's original environment as the fail-safe fallback.
- Avoid undocumented Box64 options and privileged Android tuning.

## Architecture

```text
Winlator container and launcher
          |
          v
Existing Box64 preset environment
          |
          +---- NLEE validation and policy (optional)
          |
          v
Process launcher -> Box64 -> Wine -> Windows application
```

NLEE does not replace Box64, Wine, or Winlator's filesystem/runtime.

## Repositories

- NLEE engine: https://github.com/suisuisui734-spec/NLEE-Engine
- Official Winlator upstream: https://github.com/brunodev85/Winlator

## CI

GitHub Actions runs:
1. NLEE native core build and CTest on Linux.
2. NLEE JNI shared-library compile for Android `arm64-v8a`.

These checks are not an APK build. The Winlator source adapter and APK workflow will be added only after the official upstream revision, submodules, and launch integration points are audited.

## Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Roadmap](docs/ROADMAP.md)

## Performance policy

Unknown Box64 versions must fall back to the original Winlator environment. Any performance claim requires repeated controlled device benchmarks, including average FPS, 1% low, frame-time P95, CPU/RAM use, crashes, and thermal behavior.
