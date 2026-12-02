# Phase 5 — Safe staged runtime installer

## Implemented prototype

The engine now contains `NleeRuntimeInstaller`:

- Copies the user-selected archive into app-private storage and hashes that snapshot before parsing, reducing the risk that the selected source file changes between verification and extraction.
- Re-runs the TAR.ZST verifier against the private snapshot.
- Extracts only regular files and directories into a fresh per-component staging directory.
- Rejects absolute/traversal paths, malformed separators, duplicate/case-colliding paths, links, special entries, excessive entry counts, oversized files, and excessive expanded size.
- Checks free storage while extracting and keeps a 64 MiB reserve.
- Creates parent directories one segment at a time and rejects symlinked parents.
- Discards setuid/setgid/sticky permission bits and preserves only ordinary read/write/execute bits.
- Publishes the completed version directory, then atomically renames a small active-version pointer. The previous pointer is not changed if staging or activation fails.
- Stores optional runtime files under app-private `filesDir/nlee-runtimes`; it does not modify a container prefix or the base APK payload.
- Enforces the current NLEE Box64 policy gate: only Box64 0.4.4 is accepted.

## Runtime version selection API (engine only)

The engine now exposes `getInstalledVersions`, `getActiveVersion`, and `activateInstalledVersion`. These APIs enumerate app-private version directories and atomically switch the NLEE package-store active pointer to an already-installed version. They do not alter Winlator containers or the active rootfs, and no user-facing rollback control is wired yet. This API still requires automated tests and Android validation.

## Not yet enabled in the app

This is an installer engine/API prototype, not a finished user-facing runtime manager. The following remain before release:

1. Add a manual package picker and trusted manifest editor/import flow.
2. Bind the SHA-256 and metadata to a trusted source. A user-entered checksum only detects corruption if the checksum itself is obtained through a trusted channel; it does not authenticate the publisher.
3. Add manifest schema/version validation, publisher signature verification where official signing metadata exists, and conflict checks for runtime combinations.
4. Add UI for installed/active versions and a deliberate rollback action.
5. Add automated tests using valid and adversarial TAR.ZST fixtures, including interrupted extraction, low-storage, duplicate path, symlink-parent, and activation-failure cases.
6. Run the Android APK workflow, inspect the packaged classes/native libraries, then perform a device smoke test.

## Safety boundary

The installer does not copy runtime files into Winlator's active rootfs and does not alter existing containers. It stores versioned payloads in app-private storage. The active pointer is currently an isolated NLEE package-store record; the Box64/Wine launch path does not yet consume it. Therefore this milestone does not yet switch the runtime used by a game.

Do not enable this prototype for production packages until the integration, test fixtures, signature policy, and device validation are complete.
