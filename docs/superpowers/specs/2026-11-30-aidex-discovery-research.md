# AiDEX X discovery follow-up

The installed foreground probe matched the selected sensor once, then received
no valid manufacturer frame; a later scan timed out. The official application
now displays current glucose after warmup, and iOS lists the sensor as connected.
These observations exclude ongoing warmup as the current explanation. They do
not identify which advertising, authentication or firmware behavior caused the
probe failure; no BLE capture for this attempt is available.

The user explicitly confirmed force-closing the official app before every hiro
attempt. Do not attribute this failure to leaving the official app running.
The old probe already scans without service filters; the service-filter gap
belongs to the pending native driver, not a proven cause of that probe failure.
The user also observed that the named device appears in iOS Bluetooth settings
only after official activation. This supports investigating activation-time
pairing/bonding; settings visibility alone does not establish whether the sensor
advertised beforehand, nor expose the application's PAIR credential.

The later screenshot's `notFound` outcome is generated only while the probe is
still scanning, after 45 seconds measured from scan start. It therefore reports
no matching advertisement name in that window; it cannot diagnose rejection by
F001/F002 because the probe never connects or authenticates. The earlier matched
state was during warmup. Do not merge these attempts into a claimed post-warmup
authenticated connection without readings.

## Public implementation evidence (checked 2026-11-30)

- [Arrow36's reader](https://github.com/Arrow36/aidex-x-linx-ble-reader)
  is a Windows advertisement reader, with no GATT connection or pairing. Its
  documented test device was a removed, fully worn second-generation sensor.
  This does not establish reliable background reception on an iPhone.
- [Juggluco's sensor guide](https://www.juggluco.nl/Juggluco/sensors/)
  documents direct AiDEX X support from 10.7.0 and LinX from 10.7.2. Its takeover
  procedure stops the previously connected application; transferring to a
  different phone is a distinct unpair operation. Neither simultaneous app
  authentication nor a destructive reset is a prerequisite established for
  this user's same-phone case.
- [JugglucoNG native connection](https://github.com/ctqvva/JugglucoNG/blob/82bc2fb7823be5dbce69c1f98c5d5a406112646c/Common/src/main/java/tk/glucodata/drivers/aidex/native/ble/AiDexBleManager.kt)
  uses per-sensor F001 PAIR credentials, F002 BOND/session exchange, sequential
  notification subscriptions, decrypted F003 data and connected 0x11 queries.
  Saved-key reconnect differs from a fresh challenge. No reset, activation,
  calibration or raw-current conversion is required by our read-only takeover.
- [iGlucco's iOS discovery](https://github.com/ctqvva/iglucco/blob/main/iGlucco/Services/Bluetooth/BLEManager.swift)
  scans without service filters: its source explicitly notes that AiDEX may not
  advertise F000/181F. Checked file blob: 709c1ba0767e2ba230412e4a5ef38ea58d9aff3d.
- [Apple's connected-peripheral API](https://developer.apple.com/documentation/corebluetooth/cbcentralmanager/retrieveconnectedperipherals(withservices:))
  returns system-connected peripherals, including other apps' connections. A
  local CoreBluetooth connection is still required before interacting with one.

## Narrow correction to the pending native driver

Keep known-UUID reconnect first. Before scanning, inspect system-connected
AiDEX-service peripherals and select only a unique exact match for the user's
runtime serial. Missing, unrelated and ambiguous names must not select a device.
Continue existing DIS serial validation, per-sensor authentication and validated
sample gates after connecting; a cached name is only a discovery candidate.

Initial foreground discovery must not require advertised service UUIDs. Keep
service-filtered discovery in the background, known UUID reconnect and state
restoration. Prefer an advertisement's explicit name over the peripheral's
cached name when both exist; never override a conflicting advertised serial.

The old probe remains display-only. Users must select the formal MicroTech
AiDEX X CGM entry in the new build. Do not end, clear, reset or unpair an active
sensor to work around discovery. Exact firmware authentication and continuous
locked-screen delivery remain physical-device checks; software CI cannot prove
them. If concurrent application authentication fails, test a non-destructive
same-phone handoff with the official app closed only after hiro is available.

## Verification

Add regressions for a connected sensor with no advertisement, multiple sensors,
missing names, ambiguous matches and lookalike serials. Confirm RED, then GREEN,
run the full AiDEX package and iOS compile, and validate the complete host app
and Medtrum driver. Retain raw CI logs and source SHAs before internal publishing.
