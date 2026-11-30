# Hardware validation

**This file is a template until the repository owner fills it in. No row has been run.**
Every cell below reads `Not run`. A variant stays experimental until its own row is complete
under the acceptance rules below *and* `SibionicsVariant.isHardwareVerified` is edited for it
(see "Closing a row"). The repository stays a prerelease until then; do not tag a release on
the strength of the simulator suite.

The kit has no hardware verification yet. Nothing in this file is a claim about accuracy,
lifetime in service, or vendor support.

## Matrix

Columns: setup, first reading, 24 h run, airplane-mode reconnect, app restart with state
restoration, sensor end, firmware, runner. The six run columns record `Pass`, `Fail`, `Not run`
or `Unsupported`, with a one-line note where a failure needs explaining. Firmware records the
version string the sensor or its own app reports, or `not exposed`. Runner records a role.
Acceptance is per column, so a row can pass: every run column `Pass`, Firmware recorded (a
version or `not exposed`), Runner non-empty.

`Unsupported` is the record for a variant that cannot resolve its Bluetooth address through
GATT. That is a result, not something to patch with private API; it fails the row for release
purposes.

| Variant | Setup | First reading | 24 h run | Airplane-mode reconnect | App restart with state restoration | Sensor end | Firmware | Runner |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| GS1 EU (`eu`) | Not run | Not run | Not run | Not run | Not run | Not run | Not run | Not run |
| Hematonix (`hematonix`) | Not run | Not run | Not run | Not run | Not run | Not run | Not run | Not run |
| GS1 CN (`chinese`) | Not run | Not run | Not run | Not run | Not run | Not run | Not run | Not run |
| SiBionics 2 (`sibionics2`) | Not run | Not run | Not run | Not run | Not run | Not run | Not run | Not run |
| GS3 (`gs3`) | Not run | Not run | Not run | Not run | Not run | Not run | Not run | Not run |

## How to run a row

Run one variant at a time, on the owner's own sensor and phone, with a working alternative
CGM and a fingerstick meter available. Do not put sensor serials, batch numbers, Bluetooth
addresses or account details in this repository; keep them in a private notebook and record
only the variant, the dates and the pass/fail result here.

Record before starting:

- variant as the kit detects it after scanning, and what the label actually is (GS1 data
  matrix, or the QR/probe-code label for SiBionics 2);
- iOS version, phone model, and the host app build number;
- sensor insertion time.

What each column means:

1. **Setup** — scan the label, confirm the kit selected the expected variant, confirm the
   review screen shows the 120-minute warm-up, confirm setup never demands a calibration
   step (a reference reading is offered later, in settings), and confirm the sensor connects
   to the FF30 service. `Pass` means the sensor is paired and
   the app is waiting for the end of warm-up, not reporting a value.
2. **First reading** — after warm-up ends, a value appears within one reading interval
   (1 minute) and continues at 1-minute spacing. Nothing is published during warm-up or
   while history is replaying. `Pass` means values arrive and no value arrived early.
3. **24 h run** — leave the app in normal use for 24 hours, including background time. Take
   the diagnostics export at the end. `Pass` means a sample roughly every 1 minute with no
   gap longer than 3 minutes, no crash, and no repeated sample times in the host's glucose
   history.
4. **Airplane-mode reconnect** — with readings flowing, enable airplane mode for 10 minutes,
   then disable it. `Pass` means the kit reconnects within 5 minutes, replays the missing
   minutes, and does not duplicate the samples that were already delivered.
5. **App restart with state restoration** — force-quit the host app, relaunch it. `Pass`
   means the sensor is kept (no re-pairing, no new sensor record), the stored cursor is
   restored, the missing history is replayed, and the warm-up is not restarted.
6. **Sensor end** — plan the wear to reach the end of the official lifetime (14 days for GS1
   EU, Hematonix, GS1 CN and GS3; 22 days for SiBionics 2). `Pass` means lifetime progress
   reaches 100% / critical at the official lifetime and no screen presents remaining wear, or
   wear already used, as longer than the official window. Record what the UI showed on the day
   after the official end. A `Fail` here is a release blocker.

   The driver's session-validity window is longer than the official lifetime, and the owner
   must know this before judging the column. `SibionicsCGMManager.hasSensorLife` compares the
   sensor's age with `SibionicsVariant.expectedLifetime`, and that result is
   `CGMManagerStatus.hasValidSensorSession` from `SibionicsCGMManager.cgmManagerStatus`.
   The host consumes that status and logs "Sensor session started"/"Sensor session ended" on the
   transition, so it is not an internal display detail. The exact values are:

   | Variant | Official lifetime | `expectedLifetime` (session stays valid) | Beyond official |
   | --- | --- | --- | --- |
   | GS1 EU, Hematonix, GS1 CN | 14 days | 23 days 19 h 41 m (`572 h - 19 min`) | +9 days 19 h 41 m |
   | SiBionics 2 | 22 days | 23 days | +1 day |
   | GS3 | 14 days | 15 days 12 h | +1 day 12 h |

   So the kit, and the host, keep treating the session as valid past the official end for that
   extra window. That is the current behaviour, not an advertisement, and the row must record
   it rather than assume the session ends at the official lifetime. Ending it at the official
   window would be a code change with its own test, not a documentation edit.

7. **Firmware** — the kit does not read a firmware string. Record what the sensor or its
   own app reports; if nothing is exposed, write `not exposed` rather than guessing.
8. **Runner** — a role, not a name: `owner`, or `owner + <role>` if someone else watched.
   No personal names, no device names.

A row is complete when every run column (setup through sensor end) says `Pass`, the Firmware
cell holds a version or `not exposed`, and the Runner cell is non-empty. Anything else leaves
the variant experimental. A complete row is still not a release by itself: the app only reads
`isHardwareVerified` from source, so the closure step below is mandatory.

### Where the evidence lives

- The kit's diagnostics ring: sensor settings → Diagnostics, last 200 lines, with a
  "Share diagnostics" button. Serial numbers and Bluetooth addresses are not logged; lines
  carry a hashed identifier.
- The unified log, same lines:
  `log stream --predicate 'subsystem == "HiroSibionicsKit" && category == "cgm"'`.
- The host app's own CGM history (LoopKit) for duplicate and gap checks.
- The kit's persisted `rawState` and sample journal, if a row needs a deeper look.

Attach nothing from a real sensor to this repository. A support report may quote a
diagnostics export only after removing sensor identifiers and timestamps that identify the
wear.

### Closing a row

The app does not read this file. `SibionicsVariant.isHardwareVerified` is a computed constant
that returns `false`; `SibionicsVariantTests.testVariantIsExperimentalUntilHardwareVerified`
asserts that no variant is verified. A completed row changes nothing in the app until the
source changes:

1. Edit `isHardwareVerified` to return true for that variant only, for example
   `switch self { case .eu: true; default: false }`. Do not flip a variant whose row is not
   complete.
2. Update `testVariantIsExperimentalUntilHardwareVerified` to assert exactly that set, so a
   second variant cannot be flipped without its own row.
3. Run the kit tests and the full scheme. The setup confirmation gate follows the constant
   (`SibionicsSettingsViewModel.pair()`), so the variant stops asking for
   the experimental acknowledgement; that is the intended effect.
4. Commit the row, the constant and the test together, and name the row in the commit message.

Until step 1 lands, this file is evidence, not state.

## Upgrade path check

**Not run.** Steps 2 and 3 of the task brief (running rows on real hardware) were not
performed; no sensor was attached. The owner runs this on a device that already has an
active sensor from the previous SiBionics driver:

1. Install the new build over the old one and open the sensor settings.
2. Confirm the "restoring history" state appears without tapping anything: the first connect
   starts the replay from the sensor's first minute, and no value is published from the cold
   pipeline before the replay is contiguous. The cursor from the previous manager is present
   (the new manager keeps `SiBionicsCGMManager` as its identifier).
3. Confirm one live reading arrives after the replay.
4. Confirm the calibration-drop notice appeared once, with the first published reading, and
   that acknowledging it keeps it dismissed for the current session epoch. The acknowledgement
   is stored per epoch, not per sensor: a reset on the same sensor starts a new epoch and the
   notice appears once more. The old points are not migrated; adding a reference reading on
   the settings screen is a separate, optional action.
5. Add one synthetic reference at the newest reading's minute and confirm the next published
   value moves by the expected fraction, the reference survives a relaunch, and removing it
   returns the value to the factory series. Use a sugar-water check or a known meter value;
   never record a real fingerstick or serial in this file.

Record the outcome in a dated note below the matrix. Until this is done, the upgrade path is
covered only by unit tests (`SibionicsStateTests`, `SibionicsSettingsViewModelTests`) and by
simulator runs.

## DIY ethics checklist

The checklist is `AndroidAPS/docs/diy-ethics.md` in the sibling AndroidAPS checkout (from this
repository: `../AndroidAPS/docs/diy-ethics.md`; the file is untracked in that checkout, so other
clones may not have it). That file is written for pump drivers, so its actuator-command section
has no counterpart here: a CGM reader moves no insulin. Its white-zone items and its "Vendor as
hostage, not enemy" section apply, and they are the ten rows below.

An item is `Pass` with a file or test as evidence — or, for the capture origin, a dated owner
attestation. `Unverified` is kept only where the evidence genuinely does not exist in the
repository; it is not a `no`, but it must be closed before a release is claimed.

Result: **nine of ten items pass; one is `Unverified`** (`Conservative, gated writes`: the
maintenance reset is off by default and has never run on a sensor). The capture origin is a
dated owner attestation. No security finding has surfaced from this work, so there is nothing
to disclose.

| Check | Result | Evidence | Residual |
| --- | --- | --- | --- |
| Own device | Pass | Owner attestation, 2026-11-29: every capture, fixture and byte vector in this repository came from sensors the owner bought and wore; no traffic was taken from anyone else's sensor. Two classes of data exist: protocol byte vectors (handshake, framing, crypto and packet test vectors, with placeholder identities) and scrubbed numeric traces (`SibionicsCore/Tests/SibionicsCoreTests/Fixtures/v116a_startup.json`, `v115g_replay.json`, keys `index`, `raw`, `temp`, `expectedMgdl` only). No serial, address, account or name is present; `NOTICE` states no vendor binaries are redistributed. | The attestation is the record; the fixture keys and the placeholder rule are the audit trail. |
| No business circumvention | Pass | The kit adds no payment, licence, subscription or region check, and contains no purchase, entitlement or network code. Variant selection follows the label on the sensor the user bought; it bypasses nothing because the sensor's local protocol has no such gate. MIT-licensed, with no monetisation path. | None. |
| No device/infrastructure abuse | Pass | One BLE central per sensor: it scans for the FF30 service with `AllowDuplicates: false`, connects, subscribes, and disconnects only its own peripheral (`SibionicsCentralTransport`). No jamming, scan flooding, scraping or forced-disconnect code, and no call that could disconnect another app's link. No backend traffic. | None. |
| No shipped deception of vendor systems | Pass | No cloud or companion service exists in the kit, so there is no origin or identity to forge and no access control to defeat. The V120 handshake presents the variant's product-line application identifier to the user's own sensor — what the official app presents for that hardware — and `NOTICE` documents it. No bond or identity spoofing. | None. |
| Don't ship vendor master secrets | Pass | Only the five product-line app IDs and registration keys ship (`SibionicsVariant.appID` and `SibionicsVariant.registrationKeyHex`), all already public in JugglucoNG per `NOTICE`; no firmware image, signing key or backend credential is in the tree. The per-user material (serial, address, probe code) is an identifier of the user's own sensor, not a credential: the sensor accepts the connection without a user secret, so knowing the serial grants no access. Log lines carry a hashed identifier (`HiroSibionicsKit/SibionicsLogger.swift`). | The serial and address are persisted in LoopKit's `rawState`, which travels with app backups, rather than in the Keychain. That is a privacy consideration, not a leaked secret: no session key, password or backend credential is persisted. If a future protocol adds one, it belongs in secure storage. |
| Conservative, gated writes | Unverified | The only state-changing command is the SIBIONICS2 maintenance reset; the other writes are the V120 handshake/authentication frames and history requests that every connection needs. The reset is off for a sensor this build has never driven: a fresh SIBIONICS2 state starts at `SibionicsResetPolicy.defaultDays` (disabled) and only an explicit settings toggle persists a day count. A version-1 state that carries the pre-toggle 22-day default (versionless, or re-encoded by the first round-1 build) is migrated to disabled. When the reset is enabled, `SibionicsResetPolicy` decides when it is due (22-day window, 4-hour lead) and an automatic write happens only inside the comfort gate (glucose 80–180 mg/dL, rate at most 2 mg/dL/min, six-hour backoff, no postponement). A due reminder is persisted, published as a CGM event and shown as a status highlight; it can be postponed for two hours, and the postponement is persisted. A `forced` decision at the end of the expected lifetime is never written automatically: while the reset is enabled it becomes a persistent warning for the user to act on, and while it is disabled no reminder or warning is shown at all. `executeReset()` refuses to write with the policy off. Covered by `SibionicsResetPolicyTests` and the manager tests. It has never been exercised on a sensor. | The checklist requires an irreversible write to be exercised on hardware before it is trusted. Closes with the first hardware row that runs a reset; until then this row stays `Unverified`. |
| Fail-safe | Pass | Publication requires a finite pipeline value inside 39–500 mg/dL, past warm-up, with no replay in flight and a non-terminal session; a reading older than 15 minutes cannot move the reset comfort gate; a wrong-variant counter and bounded replay/GATT watchdogs turn ambiguity into no value rather than a guess. Tests: `SibionicsCGMManagerTests`, `SibionicsConnectionSessionTests`, `SibionicsResetPolicyTests`. | None. |
| Honest labelling | Pass | `README.md` states unofficial, no affiliation or endorsement, no accuracy claim, prerelease and no hardware row; the UI marks every variant experimental and refuses to pair without explicit confirmation (`SibionicsSettingsViewModel.pair()`); no screen imitates the official app's identity to the user. | None; the `Not run` matrix is the honest limit. |
| Open and non-commercial | Pass | MIT (`LICENSE`), full source, and no telemetry, analytics, advertising or payment code; `NOTICE` records the provenance and the written grant. | None. |
| Vendor as hostage, not enemy | Pass | Copy is neutral: the reset is described as the maintenance reset the vendor app performs, and wear past the official lifetime is called unsupported rather than attacked (`settings.reset.footer` in `SibionicsSettingsView`). No security finding has surfaced from this work, so there is nothing to disclose; if one appears, it goes to the vendor before publication. | No security contact exists yet. Publish one before a public release so a future finding has a route; this is a documentation gap, not a finding. |

The checklist is applied to the shipped tree only. It does not validate the vendor
conversion pipeline's licence position; that is recorded separately in `NOTICE` and in
`SibionicsCore/Sources/SibionicsCore/Pipeline/Vendor/NOTICE`.

## Plugin note

The Loop plugin bundle has been load-tested in the iOS simulator only:
`HiroSibionicsKitTests.testPluginAdvertisesSibionicsManager` reads the built `.loopplugin`,
checks the `LoopPluginBundleKey` keys, loads the principal class and asks it for the manager
type. That exercises bundle shape and class loading, not a real host on a device.

A real host load is still required: install the host app on a device, open the CGM picker,
select SiBionics, and confirm the plugin appears, the onboarding screen renders and the
settings screen opens. Record it with the first hardware row; until then the plugin is
simulator-verified only.
