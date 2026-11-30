# HiroSibionicsKit

An independent, MIT-licensed CGM kit for SiBionics sensors. It reads the sensor directly over
Bluetooth Low Energy through LoopKit, with no account and no vendor app involved.

HiroSibionicsKit is **unofficial**. It is not affiliated with, endorsed by or supported by
SiBionics, and it makes no accuracy claim. Readings feed an automated insulin delivery system,
so treat it as experimental software: keep a working alternative available and never act on a
number you have reason to doubt.

**Release status: prerelease — no hardware validation yet.** The simulator suite passes, but
no row of the [hardware validation matrix](docs/hardware-validation.md) has been run on a real
sensor. No sensor model is marked hardware-verified, so every variant stays experimental.

## Supported sensors

| Variant | Notes | Hardware validation |
| --- | --- | --- |
| GS1 (EU) | Label printed as GS1 data matrix | Experimental — not yet tested on hardware |
| Hematonix | Hematonix-branded GS1 sensor | Experimental — not yet tested on hardware |
| GS1 (Chinese) | Chinese-market GS1 sensor | Experimental — not yet tested on hardware |
| SiBionics 2 | Requires the 14-character probe code from the QR label | Experimental — not yet tested on hardware |
| GS3 | GS3 sensor family | Experimental — not yet tested on hardware |

A variant stays labelled experimental until its hardware row is complete and
`SibionicsVariant.isHardwareVerified` is updated (the closure step is in the matrix); an
experimental variant requires explicit confirmation during setup. Wear beyond the official
sensor lifetime is not advertised: the screens show the official lifetime. The driver's
session-validity window is longer than that, and the exact per-variant values are recorded in
[docs/hardware-validation.md](docs/hardware-validation.md) rather than here.

## Reference readings

The kit has no general calibration engine, but it can correct the published value with a
**reference reading**: a fingerstick value, or the value the vendor app showed, entered with
the minute it was taken. The correction is a direct port of the vendor-compatible
`applyIntegratedCalibration` in JugglucoNG and is applied to the sensor's *displayed* value —
the stage the vendor app itself calibrates. Up to 35 mmol/L (630 mg/dL) references are
accepted, a single reference is applied at reduced confidence, several are blended by a
weighted fit, and a reference loses influence with age over a five-day half-life (the same
constants as JugglucoNG). The stored history is replayed through the same correction, so a
reference added today also fixes the graph behind it.

With no references the factory value is published unchanged, byte for byte. The settings
screen lists the active references, their dates and the sensor value each was anchored to,
and shows the vendor core's *active* sensitivity next to the configured one. If a reading
looks wrong, a reference is optional — checking with a fingerstick and, if needed, stopping
the sensor remains the right response.

## Upgrade notice

If you used SiBionics through a sensor kit bundled with your Loop app before, your existing
sensor is kept across the upgrade: the kit reads the previously persisted manager state and
continues the wear instead of starting over. If that state cannot be read, setup starts fresh
rather than guessing.

The previous driver could apply fingerstick calibration points. Those points are not migrated:
they were taken against a different pipeline, and the kit stores the sensor value each
reference was taken against, which it cannot recover for an old point. The dropped points are
announced once, with the first published reading, so the sensor is not changed without the
user being told. Acknowledging the notice dismisses it for the current session; the sensor's
own history is replayed so readings continue without a gap. A maintenance reset starts a new
session, so the notice appears once more after it.

## Requirements

- iOS 17.6 or later.
- LoopKit and LoopKitUI built alongside the kit (the kit resolves both frameworks through
  `$(BUILT_PRODUCTS_DIR)`; there is no SwiftPM dependency on LoopKit).
- The scanning host app must declare `NSCameraUsageDescription` in its `Info.plist`. The kit
  scans the sensor's label with `AVCaptureSession`, accepting the GS1 data matrix and a QR
  print of the same payload; a host without the key is terminated by iOS the moment the
  scanner opens, so the kit checks for it and shows an explanatory message instead. Adding the
  key is a host-app requirement, not something the kit can supply. Pairing never depends on
  the camera: the full code can be pasted on the scan screen, and the SiBionics 2 calibration
  serial can be typed because the scan derives that identity from the serial alone.

## Provenance

The SiBionics support in this repository is a port, in this order, of:

1. the Swift SiBionics implementation in the iGlucco project (the starting baseline);
2. the same support as carried in the iOS sensor kit TrioSensorKit;
3. the Kotlin reference implementation in JugglucoNG, which is the behavioural source of
   truth for identity derivation, protocol handling, session and reset policy, and the
   conversion pipeline.

The sources come from two tiers, licensed on different grounds:

- **Protocol layer** — QR/identity parsing, AA55 framing, the RC4 keystream, the V120
  handshake, packet and history decoding. This is interoperability work on the author's own
  code, and the recorded grant covers it.
- **Vendor conversion pipeline** — the recovered translation under
  `SibionicsCore/Sources/SibionicsCore/Pipeline/Vendor/`. It was produced from the official
  binary, not from the author's source code, so no author's consent can license the vendor's
  algorithm. It lives in its own directory with its own NOTICE, every generated file names its
  source file, SHA-256 and translator version, and the protocol layer stands on its own if the
  pipeline ever has to be removed or replaced. Shipping it is a deliberate, documented risk.

The written grant is held by the repository owner; its date and the categories of files it
covers are recorded in [NOTICE](NOTICE).

## Development

The protocol, setup and pipeline code lives in `SibionicsCore`, a dependency-free SwiftPM
package that builds on macOS:

```bash
cd SibionicsCore && swift test
```

The iOS targets are generated from `project.yml` with XcodeGen. Use the wrapper script, not
bare `xcodegen`: XcodeGen cannot express the plugin's `.loopplugin` product reference, and the
script fixes it after generation (bare `xcodegen generate` leaves the plugin referenced as a
`.framework`).

```bash
Scripts/generate-project.sh
```

Check that the generated pieces are intact before building or committing:

```bash
Scripts/verify-generated.sh
```

It fails when the project or the plugin scheme references the plugin as a
`.framework` instead of `.loopplugin` (which a bare `xcodegen generate` does),
when a file under `SibionicsCore/Sources/SibionicsCore/Pipeline/Vendor/` loses its
`GENERATED — do not edit.` header, or when
`python3 Scripts/test_port_vendor_cores.py` fails. It also regenerates the project
and fails when the committed `HiroSibionicsKit.xcodeproj` or
`HiroSibionicsKit.xcworkspace` differs from what `project.yml` and the current source
tree produce, so a file added without regenerating cannot pass unnoticed: run
`Scripts/generate-project.sh` and commit the result. Outside a git checkout that
last check is skipped with a warning. The project is generated with XcodeGen 2.45; a different
version may rewrite it, so regenerate and commit after upgrading. GitHub Actions installs XcodeGen
with Homebrew, then runs this script and `cd SibionicsCore && swift test` on every push and pull
request (`.github/workflows/ci.yml`).

To build and test outside a Loop app, open `HiroSibionicsKit.xcworkspace`. It references this
project and a sibling LoopKit checkout; adjust the workspace if your LoopKit checkout lives
elsewhere.

A green build is not evidence that the driver works: every defect found so far on real
hardware lived in the transport, the session or the publication gate, which the simulator
never exercises. Before claiming a build works, run the device procedure in
[docs/device-testing.md](docs/device-testing.md) — build, install, launch, read the logs,
inspect the journal, and record the outcome in
[docs/hardware-validation.md](docs/hardware-validation.md).

## License

MIT — see [LICENSE](LICENSE). Provenance, the two-tier licensing of the protocol layer and the
recovered conversion pipeline, and the recorded written permission are in [NOTICE](NOTICE).
