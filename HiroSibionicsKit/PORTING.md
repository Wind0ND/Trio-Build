# Hiro SiBionics integration

Imported from JetFoxy/SibionicsKit `50ec3eafeb4e3bb6fbe91f7d9c004d2d43674470`.
The upstream MIT license, NOTICE and vendor NOTICE are retained verbatim. The three generated vendor algorithm sources and runtime are unchanged.

Products/modules: `HiroSibionicsKit`, `HiroSibionicsKitUI`, optional plugin `HiroSibionicsKitPlugin`.
Manager: `HiroSibionicsKit.SibionicsCGMManager`, persisted plugin identifier `SiBionicsCGMManager`.
Add `HiroSibionicsKit/HiroSibionicsKit.xcodeproj` to the host workspace; link/embed the first two frameworks as the host does for Ottai. LoopKit and LoopKitUI are supplied by the sibling `LoopKit` project in the host workspace.

Host summaries use `sensorStartedAt`, `sensorExpirationDate`, `sensorWarmupEndDate`, and `sensorIdentifier`. The first three use verified sensor evidence only. `sensorIdentifier` is sensitive and must not be logged. This manager publishes through `CGMManagerDelegate` and leaves host filtering, smoothing, APS cadence and pump rules to the host.

## Activation and models

Only legacy GS1 CN AA55, GS1 EU/Hematonix V120, and SiBionics 2 V120 are offered. All remain experimental pending actual hardware acceptance. Legacy `gs3` decoding metadata is retained for compatibility, but the connection session refuses that variant before issuing protocol writes. This port does not implement GS3 V2 or AES-OFB V3.

Onboarding defaults to attaching an existing wear. No activation is inferred from an empty app configuration. V120 onboarding has a separate explicit, default-off activation toggle. Its intent exists only for that onboarding connection and is consumed once; it is not persisted, restored, or re-armed by reconnect. A known cursor/start prevents activation even if the caller requested it. An activation command being sent is not device-confirmed success; actual warmup/start and glucose are derived from incoming sensor records. Legacy source provides no inactive-status query, and no distinct confirmed AA55 activation command; GS1 CN uses its source read/request flow and users may need the official app to activate first.

Maintenance reset remains upstream's explicit default-off SiBionics-2-only setting, including legacy/missing-choice restoration. This is not a lifetime-in-days write. No reset is part of standard activation or reconnection. Source reset confirmation/backoff semantics remain separate from activation.

Nearby BLE onboarding preserves the selected CoreBluetooth UUID in manager state. Discovery and OS restoration cannot substitute a different peripheral. Label/camera, photo QR/DataMatrix, and manual full-code entry use the same identity parser. Photos and raw codes are processed locally without diagnostics logging.

## Checks

- `swift test --package-path HiroSibionicsKit`: protocol-only package, core and lifecycle/history tests; no LoopKit, UIKit, BLE device, or full App suite.
- `swift test --package-path HiroSibionicsKit/SibionicsCore`: upstream core-only package.
- `xcodebuild -workspace HiroSibionicsKit/HiroSibionicsKit.xcworkspace -scheme HiroSibionicsKit -destination 'platform=iOS Simulator,name=<available simulator>' test`: manager/UI/persistence tests only. Select the actual available simulator, never copy the placeholder as a command.
- `python HiroSibionicsKit/Scripts/test_port_vendor_cores.py`: upstream translator checks.

Windows has no Swift/Xcode toolchain. Python/static checks cannot substitute for Swift tests, iOS compilation, or actual sensor validation. The host performs its signed App compilation gate after integrating the framework products.
