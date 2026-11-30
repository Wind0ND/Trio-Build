# Device testing

The unit suites and a green build prove very little for a CGM driver: every
failure found on real hardware so far lived in the transport, the session or the
publication gate, none of which a simulator test exercises. Use this runbook
before claiming a build works.

## What "working" means

A build is only working when all of the following hold on a real phone with a
sensor on the body:

1. the sensor is discovered and paired;
2. the first reading appears within the sensor's warm-up;
3. readings keep arriving once per minute for at least three minutes, with no
   reconnect;
4. the sensor's own numbers are plausible: temperature ≈ 30–33 °C and raw
   ≈ 5–10 mmol. `0.1 mmol` at `19.5 °C` means the sensor is not on the body (or
   you are reading a different sensor);
5. the value agrees with the vendor app within rounding, after the sensitivity
   is set correctly.

Record the result in the matrix in [hardware-validation.md](hardware-validation.md).

## Build, install, launch

The host app signs with the team configured in its override xcconfig. Build for
the device by its UDID, not a generic destination — the workspace's LoopKit is
arm64-only and a generic simulator build tries to link an x86_64 slice.

```bash
xcodebuild build \
  -workspace Trio.xcworkspace -scheme Trio \
  -destination 'platform=iOS,id=<device-udid>'

xcrun devicectl device install app --device <device-udid> <path-to>/Trio.app
xcrun devicectl device process launch --device <device-udid> <host-bundle-id>
```

`launch` fails with `Locked` unless the phone is unlocked and awake. Ask the
person holding it; do not retry in a loop.

The built app lives under
`~/Library/Developer/Xcode/DerivedData/Trio-*/Build/Products/Debug-iphoneos/Trio.app`.
If several derived-data folders exist, read `BUILT_PRODUCTS_DIR` from
`xcodebuild -showBuildSettings` for the same destination instead of guessing.

## Tests

The iOS test runner on some hosts cannot bootstrap. The symptom is
`The test runner hung before establishing connection` together with
`DTServiceHubClient failed to bless service hub` / `launchd_sim ... Operation not
permitted`; it reproduces on every simulator and unrelated workspaces, so it is
the host, not the code.

- Core logic: `cd SibionicsCore && swift test` (always works).
- Kit targets: `xcodebuild build -workspace HiroSibionicsKit.xcworkspace -scheme
  HiroSibionicsKit -destination 'platform=iOS Simulator,name=iPhone 17'` — build
  only. The kit's XCTest suite belongs to CI.
- Host app tests: the host scheme that carries the test target (in Trio:
  `-scheme "Trio Tests"`), and only when the runner works.

## Reading the logs

```bash
idevicesyslog -u <device-udid> archive logs.tar --age-limit 900
mkdir logs.logarchive && tar -xf logs.tar -C logs.logarchive
/usr/bin/log show --archive ./logs.logarchive --info --debug \
  --predicate 'subsystem == "HiroSibionicsKit"'
```

`log show` hides Info and Debug lines unless `--info --debug` is passed; without
them the kit looks silent and you debug the wrong layer. For a live tail use
`idevicesyslog -u <device-udid>`.

## The journal is the ground truth

The kit writes one append-only journal per sensor under the host's Application
Support directory. The file name is `journal-<sha256(serial)>.bin`, so hashing a
known serial proves which physical sensor the app is paired to.

Format: `SBRJ` + one version byte, then 29-byte big-endian records:
`index i32, timestampMs i64, rawMmol f32, temperatureC f32, impedance f32,
variant u8, crc32`.

Pull it and inspect the last records before blaming the algorithm:

```bash
xcrun devicectl device copy from --device <device-udid> \
  --domain-type appDataContainer --domain-identifier <host-bundle-id> \
  --source "Library/Application Support/HiroSibionicsKit" --destination ./journal
```

## Troubleshooting

| Symptom | First check |
|---|---|
| App crashes on launch, `Library not loaded ... PackageProduct.framework` | A local SwiftPM product is linked dynamically. The core must be compiled into the kit target, not linked as a package product. |
| Sensor never appears / never connects | Discovery must not filter by advertised name. Match address, alias, last-6 or the QR short name. |
| Connected, authenticated, then silence | V120 is request-driven: poll `dataRequest(lastIndex:)` once a minute while streaming. |
| Line hugs the bottom of the chart | Journal says `0.1 mmol` / `19.5 °C` — the sensor is not on the body, or it is a different sensor. Confirm the journal hash against the serial you mean to read. |
| Values offset by tens of percent | Sensitivity was not derived from the QR short code (BLE pairing falls back to the variant default). Set it in Settings → Sensitivity and confirm against the vendor app. |
| Cannot delete the sensor | The delete action lives inside the kit's own settings screen; the host does not draw one for plugin managers. |
| Old data keeps replaying after re-pairing | `delete()` must remove the journal; a fresh pairing over a multi-week ring must fast-forward to the current index instead of draining it. |

## Privacy

Device UDIDs, sensor serials, BLE addresses and capture paths are personal data.
Keep them out of commits, docs, issues and PR text; use placeholders as above.
