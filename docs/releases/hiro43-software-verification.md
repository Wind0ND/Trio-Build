# hiro43 software verification

Production test point: `59359415b2947b1100945a3801b81b82fbfecd9d`.
Upstream dev.100: `4df4e806bda36f76cc9c6ea716506e4864d4a72f` (rechecked unchanged).
Build42 baseline: `56425e0df065fbaa3fb2734644276766234b0375`.

## Actual CI

- [Complete app and driver scheme](https://github.com/Wind0ND/Trio-Build/actions/runs/46451095760):1577 total,1533 passed,0 failed,44 existing skipped. The161 passing Medtrum cases are INCLUDED in these totals, not additional tests. Build and test steps exited0. Result bundle top-level summary and source patch inspected; source patch contains only required localization-overlay dirty markers for15 pinned submodules.
- [AiDEX package and iOS transport/setup](https://github.com/Wind0ND/Trio-Build/actions/runs/46451088699):48 tests,0 failures; iOS compile succeeded, both commands exited0.
- [Discovery RED](https://github.com/Wind0ND/Trio-Build/actions/runs/46449779061):48 tests with2 expected failing assertions on missing connected-device selection. Original46 passed. The incomplete helper was replaced before GREEN.

Actual commands (CI variables are expanded on the runner):

```sh
swift test --package-path AiDEXKit
swift build --package-path AiDEXKit --scratch-path "$RUNNER_TEMP/aidex-ios-build" --triple arm64-apple-ios17.0-simulator --sdk "$(xcrun --sdk iphonesimulator --show-sdk-path)"
xcodebuild test-without-building -workspace Trio.xcworkspace -scheme "Trio Tests" -destination "platform=iOS Simulator,name=iPhone 17,OS=26.5" -resultBundlePath "$RUNNER_TEMP/trio-tests.xcresult" -parallel-testing-enabled NO
```

Key log: `Executed 48 tests, with 0 failures (0 unexpected)`.
Driver key log: `Executed 161 tests, with 0 failures (0 unexpected)`.

## Preserved independent features

Eight existing custom module trees remain identical to42:MedtrumKit,OttaiKit,BackgroundKeepAliveKit,CGMSetupKit,SiBionicsKit,PrivacyKit,HiroBranding,HiroExtensions. AiDEXKit is deliberately enhanced for the user's separate native-CGM request. Shared host integration and the independent HiroLoggingKit normal-log policy are maintained separately.

Seven unchanged package trees reuse actual checks at250a3f22:algorithm230/lifecycle44 passed; background28/setup5/sibionics3/privacy43/logging4 package substeps passed. The historical combined job later failed in simulator setup and is not represented as a wholly successful job. The unchanged actual journal bridge has its separate2-test success proof. Cancelled queued jobs are not counted as tests.

## Device boundary

The old foreground probe never connects or authenticates. Normal post-warmup readings in the official app and the user's explicit force-closing before hiro attempts are recorded in the [discovery research](../superpowers/specs/2026-11-30-aidex-discovery-research.md). Do not blame official-app occupancy or claim that software CI reproduces the user's BLE traffic.

The new MicroTech/AiDEX X entry connects one runtime-selected serial, authenticates, validates device time/CRC/freshness, and only then permits CGM adoption. No reset/unpair/reactivation/calibration/lifetime writes are performed. Physical authentication, ongoing reception and locked-screen reliability remain unverified until user feedback. The separate Ottai new-activation lifetime request remains pending.

These are software checks before signed dispatch. Actual IPA and Apple/internal TestFlight availability are verified separately and recorded in the release evidence, not inferred from this document.
