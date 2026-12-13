# T-170: ARM64 debug APK size and repeat-build optimization

2026-12-13 · READY_FOR_VERIFY. This request explicitly authorizes debug APK
generation after the preceding source-only UI work. No new UI, business logic,
API, dependency version or asset changes were made for this task.

## Analysis before implementation

Inspected the existing signed APK, declared assets/dependencies, Flutter 3.35.7
Gradle implementation and installed AGP 8.9.1 variant API before changing the
build. Evidence: `build/apk-optimization-20261213/before-apk-analysis.json` and
`baseline-size-analysis.json`.

The historical universal APK is **206,474,811 bytes** (206.47 MB / 196.91 MiB).
Major packed-size contributors:

| Contributor | Size | Decision |
|---|---:|---|
| Native libraries, three ABIs | 134.35 MB | Build ARM64 only using Flutter ABI splits; retain every ARM64 library |
| Dart JIT kernel + VM isolate snapshot | 29.26 MB | Retain for actual debug mode, assertions and debugging |
| DEX bytecode | 6.65 MB | Retain all Java/Kotlin/plugins; no debug R8/minification |
| Bundled fonts and Material icons | About 0.96 MB | Retain branding, weights, icons and licenses; little safe saving |
| Archive overhead/gaps | 34.87 MB | New ABI artifact avoids the historical archive's large gaps; no cache deletion |

The universal native payload includes 56.48 MB ARM64, 34.54 MB ARMv7 and
43.33 MB x86_64. The ARM64 Vulkan validation library alone is 14.83 MB
uncompressed; it is deliberately retained to preserve debugging. SQLCipher is
also retained for encrypted offline storage. The large `flutter_assets` total
is primarily debug runtime/program data, rather than oversized app artwork.

The old archive has large gaps between live ZIP entries, including 23.45 MB
after the VM isolate snapshot. This is consistent with historical incremental
repackaging, rather than an additional declared asset. The original APK is
preserved; no manual APK repacking or signature replacement was used.

## Changes

- `android/gradle.properties`: enable local Gradle task-output caching and
  parallel project work. Existing JVM/toolchain/Jetifier settings remain.
- `android/app/build.gradle.kts`: opt-in
  `-Psupplybiz.compactDebugApk=true` uses the AGP debug-variant packaging API to
  compress native libraries. Release packaging is untouched.
- `tools/build-debug-arm64.ps1`: repeatable dev/debug build using only ARM64
  splits, existing dependencies (`--no-pub`), the Gradle daemon and caches.
  Defaults to two Gradle workers and a 2 GB daemon heap; both are adjustable.
  It preserves supplied environment options, restores environment/local SDK
  properties, copies the artifact and records time, size and SHA-256.
- `tools/apk-size-report.py`: standard-library APK inventory, ZIP integrity,
  ABI/debug-payload checks and byte-for-byte uncompressed payload comparison.

Native compression reduces transfer/APK size, not installed storage. Android
extracts the libraries during installation; this can increase installation
work and storage versus directly loading uncompressed libraries. Use
`-UncompressedNativeLibraries` for the larger directly loaded alternative.
All native binary bytes remain identical.

Assets and dependencies were reviewed and intentionally retained: removing
fonts, encryption, Firebase, background work or debug instrumentation would
not meet the preservation requirements. Configuration cache was not enabled
without Flutter/plugin compatibility evidence. No SDK/dependency upgrades,
`flutter clean`, Gradle-cache deletion, obfuscation, log suppression or
debug-to-profile substitution occurred.

## Measured results

MB below means 1,000,000 bytes; MiB means 1,048,576 bytes.

| APK | Bytes | MB | MiB |
|---|---:|---:|---:|
| Existing historical universal debug | 206,474,811 | 206.47 | 196.91 |
| Current-source ARM64 debug, native libraries uncompressed | 93,814,782 | 93.81 | 89.47 |
| Current-source ARM64 debug, native libraries compressed | **59,065,998** | **59.07** | **56.33** |

Overall reduction against the existing APK: **147,408,813 bytes / 71.39%**.
Compression alone saves 34,748,784 bytes relative to the same-source ARM64
build. The historical universal APK predates preceding source-only UI fixes;
it is a historical size baseline, not a byte-identical program comparison.
The two current-source ARM64 builds are the controlled comparison.

The first ARM64 Gradle task took 106.7 seconds, including reconfiguration and
compilation of the previously edited source. A subsequent uncompressed build
took 29.67 seconds end to end. Compact packaging took **10.53 seconds**, and
an immediate identical repeated compact build took **7.64 seconds** (5.0
seconds in the Gradle task). These are warm local measurements, not a cold
benchmark or a guaranteed speedup on every machine. Repeated APK SHA-256 is
identical. Logs/result JSON are retained separately for each invocation.

## Repeatable commands

From `D:\supplybiz`, reusing the unchanged config from the preceding testing APK:

```powershell
.\tools\build-debug-arm64.ps1 `
  -ConfigFile .\build\testing-20261213\mobile-config.json `
  -AndroidSdk .\apps\mobile\build\t170-sdk
```

The SDK argument selects this machine's existing writable SDK overlay. On
another machine, omit it to use the configured installed Android SDK or pass
that SDK's path. Flutter SDK selection comes from `android/local.properties`;
`-FlutterSdk C:\flutter` is also supported. An initialized Flutter 3.35.7 /
Android toolchain and previously resolved workspace packages are prerequisites.
Run `flutter pub get` when dependencies change, not before every repeat build.
The wrapper's default artifact is:
`build/debug-arm64/SupplyBiz-dev-arm64-debug.apk`.

Equivalent Flutter command from `apps/mobile`:

```powershell
flutter build apk --debug --flavor dev -t lib/main_dev.dart `
  --target-platform android-arm64 --split-per-abi --no-pub `
  --android-gradle-daemon `
  --android-project-arg=supplybiz.compactDebugApk=true `
  --dart-define-from-file=../../build/testing-20261213/mobile-config.json
```

`--split-per-abi` matters: this installed Flutter plugin otherwise allows
multiple third-party native-library ABIs even when targeting one Flutter
engine architecture. The resulting source artifact is
`apps/mobile/build/app/outputs/flutter-apk/app-arm64-v8a-dev-debug.apk`.
Use consistent flags/config between repeats to maximize reuse. For UI iteration
on a connected ARM64 device, the existing `flutter run` workflow's hot reload
avoids repackaging APKs entirely.

Optional measurement (Python 3.11+):

```powershell
python tools/apk-size-report.py path/to/app.apk --expect-arm64-debug --output build/apk-size.json
```

## Verified artifact and preservation checks

Final artifact:
`D:/supplybiz/build/apk-optimization-20261213/arm64-compact/SupplyBiz-dev-arm64-debug.apk`.

SHA-256:
`10547a913500515099a4d1ae1d5d28fed165f92d240e4c6167c8dcffbeec3e43`.

- Compact and repeated builds succeeded; only `arm64-v8a` is packaged.
- APK ZIP CRC, Android `zipalign -c -P 16 -v 4` and v2 signature verification pass.
- Debuggable flag remains true; JIT kernel, Flutter engine, VM snapshot,
  SQLCipher and Vulkan validation payloads are present.
- Same-source compact/uncompressed comparison: no entries added or removed;
  every Dart/DEX/asset/native entry is byte-identical. The only changed entry
  is `AndroidManifest.xml`; its decoded difference is solely
  `extractNativeLibs=false` to `true`.
- Package remains `in.supplybiz.mobile.dev`, versionName `0.1.0`, minimum SDK
  24. Flutter's standard ARM64 split generates versionCode **2001** from base
  versionCode 1. A future universal APK needs a sufficient build number to
  update it; do not uninstall or clear user data to change build types.
- Signing certificate matches the previous testing APK:
  `68cf59cc0dd446dc54c4cc0e1f991caf4d9493f658edfe1c43b120e7ccf1a889`.
- Existing testing config is passed unchanged and its API URL is found in the
  compiled kernel. No new tunnel or API endpoint was created. External tunnel
  availability was not retested as part of packaging verification.
- Session-start source hashes show only the two Android build configuration
  files changed; all existing mobile/UI-kit Dart, native source, manifests,
  dependencies, assets and API config are unchanged by this task. Prior UI
  edits remain included in the newly built application.
- PowerShell syntax validation and `git diff --check` pass. No full functional
  suite rerun was needed for this packaging-only change; the preceding UI task
  has its own 398 mobile / 32 component test evidence.

Evidence: `build/apk-optimization-20261213/verification.json`,
`signature-verification.txt`, `apk-badging.txt`, `manifest-difference.txt`,
`zipalign.txt`, `source-before.json`, baseline/gap inventories, and the
`arm64-uncompressed`, `arm64-compact`, `arm64-warm` subdirectories.

This APK targets ARM64 phones/devices, not x86_64 emulators or 32-bit phones.
No device installation or end-to-end account test was performed in this task.
Physical-device/manual acceptance remains pending; no production/store release.
