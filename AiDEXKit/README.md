# AiDEXKit

Independent AiDEX protocol and Bluetooth support. The original foreground probe
remains display-only. A separate native connection is used by hiro's LoopKit
adapter (`Trio/Sources/APS/CGM/AiDEX`) for an already-activated AiDEX X sensor,
with a normal MicroTech device-catalog entry.

## Native connection

- Select each sensor by its own scanned/entered serial, never a hardcoded name.
- Discover a uniquely matching system-connected sensor before scanning; initial
  foreground discovery also handles advertisements without service UUIDs. Names
  nominate candidates only; serial/authentication/sample validation is retained.
- F001 challenge / PAIR, CRC8-checked F002 BOND, sensor-specific AES-CFB128.
- CRC16-checked native notifications and connected broadcast responses.
- Validated device session time and a durable minute watermark; no repeated,
  regressing, future or stale sample is refreshed into a new reading.
- CoreBluetooth restoration and push notifications for background operation.
  Exact firmware acceptance and sustained background delivery require device
  verification; simulator results do not establish either.
- No activation, reset, unpair, calibration, raw-current conversion or lifetime
  writes. Host freshness checks and alerts remain enabled.
- Per-sensor authentication credentials are held in the host Keychain. Only
  finite state transitions are added to diagnostics.

## Original foreground probe

- Accepts the sensor serial from a box code, photo, or manual entry. The serial
  stays in the active view and session.
- Listens in the foreground for Bluetooth advertisements with an exact local
  name match after case/whitespace normalization and one of the observed
  prefixes: `AiDEX X-` or `X-`.
- Decodes only manufacturer data with company ID `0x0059` (little-endian),
  exactly 20 following measurement bytes, and a valid proprietary checksum.
- Shows the last accepted value in mg/dL and mmol/L, the receive timestamp, and
  a local-only status. Repeated or regressing active-minute counters do not
  refresh the timestamp or emit another event.
- Stops on explicit user action, leaving the screen, leaving the foreground, or
  when the selected sensor stops advertising for 60 seconds.

It does **not** connect over GATT, write, calibrate, activate, look up a sensor
online, or infer support for other AiDEX models.

## Protocol attribution

The advertisement layout and checksum were implemented from the public protocol
description in:

- <https://github.com/Arrow36/aidex-x-linx-ble-reader>
- MIT License, Copyright (c) 2026 Arrow36

The full notice is in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). No source
from that project was copied or ported; this is a small independent Swift
implementation written from the documented layout.

## Limits

- Exact domestic firmware behavior remains unverified.
- Windows has no Apple SDK. Actual package and iOS compilation checks run in
  macOS CI, with evidence separate from physical-device validation.
- The original foreground probe remains display-only and never replaces the
  configured CGM. The separate native adapter owns formal input.

## Tests

```sh
swift test --package-path AiDEXKit
```

The decoder, matcher, session state machine and diagnostic payload are
Foundation-only and build on macOS as well as iOS. The CoreBluetooth transport
and SwiftUI screen are compiled only for iOS.

## Localization

`Sources/AiDEXKit/Resources/Localizable.xcstrings` contains Simplified Chinese
(`zh-Hans`) for every new user-facing string. The package's
`defaultLocalization` is English.
