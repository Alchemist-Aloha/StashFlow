# Testing StashFlow

Use the [source build guide](wiki/Building-from-Source.md) to set up Flutter and native dependencies before running checks. Even `flutter test` can invoke native build hooks on the host.

## Choose the test layer

| Change | Where to test |
| --- | --- |
| Client-side mapping, provider state, queue logic, or transport failures | Unit tests under [`test/`](../test/), with fakes at the boundary |
| UI state, navigation, focus, or localized controls | Widget tests under [`test/`](../test/), using provider overrides and checking what the user can see or do |
| Stash schema, authentication, or mutations | Live-server suites under [`test/e2e/`](../test/e2e/), using real Stash responses |
| Browser or native rendering, playback, and platform input | A device test in [`integration_test/`](../integration_test/) or a manual check on the affected platform |

Start with the closest existing test. For example, to check fullscreen controls:

```bash
flutter test test/features/scenes/presentation/widgets/native_video_controls_test.dart
```

For Dart changes, format the changed files with `dart format`, run `flutter analyze`, and check whitespace with `git diff --check`. Run `flutter test` after focused checks for shared state, navigation, playback, or persistence changes. For Android or native packaging changes, verify the three APKs with the [split-per-ABI build](wiki/Building-from-Source.md#android-apk). The [specification](SPECS.md#testing-and-verification) lists the regression areas to cover.

## Run against a seeded Stash server

Never point these suites at a personal or production library. They write to Stash. Set up a disposable [stash-test-server v2](https://github.com/Alchemist-Aloha/stash-test-server/tree/v2#run-it-locally). The examples assume its checkout is next to StashFlow. Run `scripts/up.sh` there, then run these commands from the StashFlow root in Bash:

```bash
set -a
source ../stash-test-server/stash-test-server.env
set +a
export STASH_FIXTURE="$PWD/../stash-test-server/fixtures/profile.json"
flutter test test/e2e
```

The live-server suite reads `STASH_URL`, `STASH_API_KEY`, `STASH_USERNAME`, `STASH_PASSWORD`, and `STASH_FIXTURE` from the host environment. Without `STASH_URL` it skips. To exclude it from a full local pass even when those variables are set, use `flutter test --exclude-tags=e2e`. Add `--dart-define=RUN_NATIVE_PLAYER=true` to the live-server command when the native playback dependencies are available and you need to verify session recovery during playback.

## Run the app on a device

The [native GUI test](../integration_test/app_e2e_test.dart) takes its connection settings through Dart defines, not the host environment. For example, with the same seeded server on Linux:

```bash
flutter test integration_test/app_e2e_test.dart -d linux \
  --dart-define="STASH_URL=$STASH_URL" \
  --dart-define="STASH_API_KEY=$STASH_API_KEY" \
  --dart-define="STASH_USERNAME=$STASH_USERNAME" \
  --dart-define="STASH_PASSWORD=$STASH_PASSWORD"
```

For an Android emulator, use the emulator's device ID from `flutter devices` and set `STASH_URL` in the Dart define to `http://10.0.2.2:9999` when the server uses the default host port. Enable `--dart-define=STASH_E2E_DELETE_FILES=true` only against a fresh disposable server with its own copy of the fixture media; that run deletes a file.

For web, follow the Chrome job in the [E2E workflow](../.github/workflows/e2e.yml). It runs WebAssembly with a same-origin Stash proxy for password login and seeds the extra AVIF and JPEG XL fixtures. A passing widget test does not verify browser decoding or native window behavior.
