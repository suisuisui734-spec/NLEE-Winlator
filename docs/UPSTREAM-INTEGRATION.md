# Upstream integration and pinned source revisions

## Source revisions

The integration build uses these exact source revisions:

| Component | Repository | Revision |
|---|---|---|
| Winlator root | `brunodev85/winlator` | `30aafbdb9eea47b92669201621e03cd2cf04540d` |
| Winlator app submodule | `brunodev85/winlator-app` | `a030f552f452158a2db64fdb32b490fa19c0b48d` |
| Vortek submodule | `brunodev85/vortek` | `b1730c5def9b575672e671aee11d79ae7adc63d1` |
| Gladio submodule | `brunodev85/gladio` | `116c0d14dedbea3bd057f98f1db138bb1efe225e` |
| NLEE engine | `suisuisui734-spec/NLEE-Engine` | `c32f167446ebe97d65c7143699a0f2d6e989646e` |

The root Winlator repository uses Git submodules for its app, Vortek, and Gladio projects. The build workflow checks out the root commit and initializes those exact gitlinks before applying the NLEE patch.

## Verified Winlator launch boundary

At the pinned app revision, the guest launch flow is:

1. `GuestProgramLauncherComponent.execGuestProgram()` creates a fresh `EnvVars`.
2. `addBox64EnvVars()` adds logging flags, DynaRec defaults, the selected Box64 preset, and the RC file.
3. Locale and container variables are added.
4. `this.envVars` is merged last, preserving per-container/user overrides.
5. `ProcessHelper.exec()` starts the process with the resulting environment.

The patch calls `applyNleeEnvironment()` immediately after step 2. NLEE therefore adjusts the Box64 preset values only when the user explicitly enables it. The existing `this.envVars` merge remains later and retains precedence.

## NLEE adapter contract

- Java class: `com.winlator.nlee.NleeNativeBridge`.
- Native library: `libnlee_jni.so`.
- JNI entry point: `nativeBuildEnvironment(String, int)`.
- Policies: 0 Conservative, 1 Balanced, 2 Performance.
- The native controller currently accepts exactly Box64 `0.4.4`.
- Unknown version, unsupported version, missing JNI library, invalid policy, or invalid generated options returns no additions.
- No additions means Winlator keeps its original preset/environment.

The Winlator app submodule at the pinned revision declares default Box64 `0.4.4`. The Winlator root's installable-component index can offer other versions; NLEE must remain inactive for those versions until separately audited and added to its compatibility table.

## Build integration

The patcher copies the pinned NLEE source into the Winlator app native source tree, copies the Java bridge into the app package, and adds a dedicated CMake subdirectory. The dedicated CMake file compiles only the NLEE core and JNI library; it does not add host test executables to the Android APK build.

The Settings screen exposes an opt-in toggle and policy selector. NLEE is disabled by default. The build workflow targets `arm64-v8a` and verifies that `libnlee_jni.so` is packaged in the resulting debug APK.

## Current verification status

- Source revisions and submodule pins: audited.
- Read-only runtime discovery adapter: added for Box64, selected Wine, glibc presence, DXVK, and VKD3D; it is copied into the Android app source by the integration patcher.
- Launch boundary and environment merge order: audited.
- NLEE Java/JNI API and Box64 version gate: audited.
- Integration patcher and ARM64 APK workflow: committed to NLEE-Winlator.
- End-to-end APK build: pending GitHub Actions result.
- Device launch test and performance benchmark: not yet performed.

Do not claim an FPS uplift from a successful compile. Performance claims require repeatable, controlled measurements on the target device.
