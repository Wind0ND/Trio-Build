# OttaiKit

Trio/Loop CGM driver for the mainland-China Ottai M8 sensor.

This target is a self-contained fork of the vendored MIT-licensed SyaiKit driver
(copyright (c) 2026 Nightscout Foundation), derived from the Syai Ultra protocol
implementation in this repository. It does **not** import, subclass, link against,
or otherwise depend on the SyaiKit target.

## Maintenance

- The wire protocol, GATT UUIDs, backend routes, signing preimages and persisted
  `rawValue` keys are shared with Syai and must not be renamed for cosmetics.
- The deployed plugin identifier (`OttaiCGMManager`) and Keychain service/account
  namespace are deliberately unchanged so upgrades keep the existing account
  session and sensor record.
- Ottai keeps its own `Documents/ottai/` log and sensor-history files. The
  historical `Documents/syai/` tree belongs to SyaiKit and is never ingested:
  it cannot be attributed to Ottai after the split, and silently importing it
  would mix two accounts. On first launch after the split the active sensor is
  restored from the persisted `OttaiCGMManager` rawState instead, whose keys
  are unchanged.
- `Scripts/gen_pbxproj.py` is the controlled generator for `OttaiKit.xcodeproj`.
  Re-run it after adding/removing target-level folders; both targets use Xcode
  synchronized folder groups, so source files themselves need no project edits.


### Explicit new-sensor lifetime programming

The pairing confirmation offers a **default-off** option to snapshot `ottaiExtraWearDays` for a fresh sensor. It requests cloud-rated seconds plus those days, capped at 30 days (a request bound, not proven hardware support). Normal activation still uses the server-provided frames unchanged.

The opted-in path performs remote authentication **without activation**, binds to retrieve that sensor's coefficients and key group, then locally authenticates a fresh link. It writes one AES-ECB/zero-padded target and requires exact readback before RTC/activate, then state 3 and a second exact readback. State 0/1/4+ is refused; state 3 can only resume the same durable activation attempt read-only. No automatic target reduction, reset, ended-sensor recovery, destruction-time or OTA write is added.

`Documents/ottai/ottai_pending_lifetime.plist` atomically preserves the selected sensor, extra-days snapshot, cloud-rated metadata, credentials, requested seconds and activation-attempt time. Missing/corrupt credentials and persistence errors stop the flow. Relaunching onboarding resumes that intent; it is cleared only after the verified sensor record is saved. Keep this file for recovery after an interrupted operation. A different sensor cannot consume the intent and its ordinary default-off activation remains available. The pairing screen can explicitly abandon an unstarted request; once an RTC/activate attempt is recorded, that ambiguous intent is retained. A second opted-in lifetime request is refused until the old intent is resolved, rather than overwriting it.

`DeviceInfo.activeDuration` remains cloud-rated. Requested and verified device durations are separate, survive restore/calibration/cloud refresh, and verified duration controls lifecycle/display without adding extra days again. Host/closed-loop glucose eligibility still uses cloud-rated wear. A successful parameter readback does not establish glucose accuracy or continued sampling beyond rated wear.

Small macOS protocol check: `python3 OttaiActivationTests/run.py` from repository root. The runner copies actual production sources into a disposable Swift package, uses simulated GATT only, and never contacts a sensor/server. Root integration supplies iOS compilation/signing. Real firmware acceptance and long-term operation require the user's fresh-sensor device test.
