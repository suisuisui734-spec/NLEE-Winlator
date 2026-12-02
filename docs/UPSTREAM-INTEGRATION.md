# Clean upstream build

The APK workflow builds the official Winlator source without applying NLEE patches.

| Component | Repository | Revision |
|---|---|---|
| Winlator root | `brunodev85/winlator` | `30aafbdb9eea47b92669201621e03cd2cf04540d` |
| Winlator app | `brunodev85/winlator-app` | `a030f552f452158a2db64fdb32b490fa19c0b48d` |
| Vortek | `brunodev85/vortek` | `b1730c5def9b575672e671aee11d79ae7adc63d1` |
| Gladio | `brunodev85/gladio` | `116c0d14dedbea3bd057f98f1db138bb1efe225e` |

## Why experimental patches were removed

The previous APK integration copied runtime inventory, package installation, ELF inspection, dependency resolution, and preflight code into the app. Those features did not optimize the active Box64 execution path. The previous environment-policy adapter also had no repeatable device benchmark proving a performance gain.

Those changes are therefore excluded from the APK build. The clean build is a baseline only; it must not be described as NLEE-optimized or faster than upstream.

## Reintroduction gate

Any future NLEE patch must:
1. Change a verified hot path or a documented Box64 setting.
2. Preserve upstream behavior when disabled or unsupported.
3. Pass ARM64 build and launch checks.
4. Show repeatable A/B results on the target Android device before performance claims are made.
