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

- `swift test --package-path HiroSibionicsKit`: protocol-only package, core and pure connection-session lifecycle tests; no LoopKit, UIKit, BLE device, or full App suite.
- `swift test --package-path HiroSibionicsKit/SibionicsCore`: upstream core-only package.
- `xcodebuild -workspace HiroSibionicsKit/HiroSibionicsKit.xcworkspace -scheme HiroSibionicsKit -destination 'platform=iOS Simulator,name=<available simulator>' test`: manager/UI/persistence tests only. Select the actual available simulator, never copy the placeholder as a command.
- `python HiroSibionicsKit/Scripts/test_port_vendor_cores.py`: upstream translator checks.

Windows has no Swift/Xcode toolchain. Python/static checks cannot substitute for Swift tests, iOS compilation, or actual sensor validation. The host performs its signed App compilation gate after integrating the framework products.

## Review correction: SiBionics 2 label binding

A QR/manual calibration window does not identify an arbitrary nearby P### transmitter. The upstream wildcard claim is removed. Without an exact known BLE transmitter name/address or explicit selected UUID, the discovery matcher rejects every arbitrary P### candidate. Both scan and OS restoration use the same strict connection gate and cannot fall back to the first restored peripheral.

For SiBionics 2 onboarding, pressing Pair after label entry opens Nearby Sensors before constructing a manager. Choosing a peripheral preserves the complete QR/manual identity (short code, probe code, serial and batch) separately from the selected CoreBluetooth UUID. Only that UUID is passed to the production transport. This applies equally with the new-activation toggle enabled.

The independent protocol test package targets macOS and compiles the actual `SibionicsLogger.swift` and `SibionicsLocalized.swift` sources. The latter owns the `SibionicsFailure.diagnosticDescription` extension used by the connection session. These are production sources, not mocks; macOS provides `os.Logger`.

## Standalone test boundary (native compile correction 2)

`SibionicsSessionTests` explicitly includes only `SibionicsConnectionSessionTests.swift`. Its events/actions, clock, protocol handshake bytes, model boundaries and reconnect/activation assertions depend only on the real `SibionicsSession` and `SibionicsCore` modules. Every core test file was also inspected for imports/types.

`SibionicsHistoryReplayTests.swift` is not a pure replay test file: it constructs `SibionicsCGMManager`, LoopKit observers/delegates, alerts/events and glucose samples. It remains unchanged in the Xcode integration target and is explicitly excluded from SwiftPM. No LoopKit shim/mock or manager import deletion was used. Production `SibionicsHistoryReplay.swift` itself remains in the native protocol target, and the native second check had already compiled it successfully.

`Scripts/verify-port.py` now audits the explicitly selected standalone test sources and rejects LoopKit/UIKit/HealthKit imports and manager types. Windows static checks do not replace native Swift tests; root runs the next consolidated check.
