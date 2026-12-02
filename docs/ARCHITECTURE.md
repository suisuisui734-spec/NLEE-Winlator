# NLEE-Winlator architecture

Winlator remains the runtime host. Box64 translates x86_64 guest code to ARM64; Wine provides the Windows compatibility layer. NLEE must not duplicate or replace either runtime.

The APK currently stays on the pinned upstream Winlator source. Experimental runtime management, diagnostics, and unmeasured Box64 environment overrides are not injected.

Future work is limited to validated CPU/Box64 hot-path improvements, followed by controlled A/B measurement on Android ARM64. No performance uplift is claimed without device measurements.
