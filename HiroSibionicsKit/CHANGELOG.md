# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this
project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] — unreleased

**Not hardware-validated.** This release has not been run against a real sensor. It is a
prerelease for review and simulator use only.

### Added

- Direct Bluetooth Low Energy reading of SiBionics CGM sensors through LoopKit, with no
  account, no vendor app and no vendor backend.
- Five variants: GS1 EU, Hematonix, GS1 CN, SiBionics 2 and GS3, each with its own
  application identifier and registration key.
- QR and label setup, including the 14-character probe code for SiBionics 2, with variant
  detection and explicit confirmation while a variant is experimental. The scanner accepts
  the GS1 data matrix and a QR print of the same payload, and the full code can be pasted
  when the camera is unavailable; a typed serial is accepted only for the SiBionics 2
  calibration serial, whose identity the scan derives from the serial alone.
- The recovered vendor conversion pipeline, in its own directory with its own NOTICE, behind a
  stock wrapper that follows the Kotlin five-sample correction cadence and persists a snapshot
  so a restart continues from the same state.
- An append-only sample journal. A restart, a journal gap or an upgrade rebuilds the
  pipeline by replaying the journal; nothing from the replay is published as a live value.
- Airplane-mode and dropped-link recovery: the missing minutes are replayed and already
  delivered samples are not published twice.
- The upgrade path from the previous SiBionics driver: the existing sensor and its persisted
  cursor are kept, the history is replayed, and the dropped calibration points are announced
  once with the first reading.
- Reference readings: a fingerstick value entered with its minute corrects the published
  glucose using a direct port of JugglucoNG's `applyIntegratedCalibration`, applied to the
  display stage the vendor app calibrates. One reference is applied at reduced confidence,
  several are blended, and a reference fades with a five-day half-life. References are stored
  with the sensor value they were taken against, survive a relaunch, and are replayed through
  the stored history; with none the factory value is published unchanged.
- Settings and onboarding screens, diagnostics export, and the Loop plugin bundle.

### Notes

- No general calibration engine: references correct the published value, but nothing writes
  LoopKit calibrations and no calibration curve is fitted beyond the vendor-compatible port.
  With no references, values come from the sensor's factory pipeline unchanged.
- Warm-up is 120 minutes and applies to every variant.
- The SiBionics 2 maintenance reset is off by default. When it is turned on in settings, a due
  reminder is shown and sent as a CGM event, can be postponed for two hours, and the reset is
  written automatically only inside the comfort gate and only after the reminder has been
  visible for that window. A forced decision at the end of the expected lifetime is a warning
  for the user, never an automatic write.
- Official lifetimes are 14 days for GS1 EU, Hematonix, GS1 CN and GS3, and 22 days for
  SiBionics 2. Nothing advertises wear beyond them; the matrix records how long the driver
  treats a session as valid.
- The Loop plugin has been load-tested in the simulator only. A real host load on a device
  is still required.

### Not validated

- No hardware row has been run for any variant. See
  [docs/hardware-validation.md](docs/hardware-validation.md).
- The on-device upgrade path has not been exercised; it is covered by unit tests only.
- No accuracy claim is made. Use at your own risk, with a working alternative available.
