# hiro host extensions

Small host adapters for independent PrivacyKit and BackgroundKeepAliveKit features. The upstream Trio source only wires routes, accepted storage, original alarm events and the existing recovery pipeline.

All custom feature owners and necessary host hooks are listed in [FEATURES.md](FEATURES.md). The Extensions menu and Settings search use the same `FeatureCatalog.swift`. The shared low-glucose acknowledgement window belongs to `LowGlucoseAlarmPolicy.swift`. Ring duration and repeat timing belong to `AlarmControlsPolicy.swift`.

- `ExtensionsSettingsView`: Settings → Trio Configuration → Extensions, after Services. Original feature/settings keys are preserved. CGM pairing/direct/probe routes remain at their original locations.
- `AlertJournalStore` / `AlertJournalView`: original issue/acknowledgement/resolution records retained for24hours, newest first, protected by the existing viewing lock and app lifecycle shield. This store is not an active-alert replay queue and is excluded from default diagnostics/backups. Scheduling or issuing does not prove audio was heard. The new journal starts recording after this update; removed historical events cannot be reconstructed.

Private history content never enters the default diagnostic ZIP. Allowlisted recovery/journal outcomes do. The repository distinguishes file absence from read/decode failures; it retries protected-data access and merges pending events before any write. Generic acknowledgement applies to active groups and never rewrites closed occurrences. The UI clears history rows while inactive or viewing-locked. Public notifications/AlarmKit remain private; active, unlocked in-app banners display original content. The synchronous snapshot shield also covers private alerts when no viewing PIN is configured. Audio selection/sounds and clinical thresholds are unchanged.

Background execution remains conditional: timers, silent audio and user actions do not guarantee revival after force-quit or indefinite running. Validate interruption notices, competing audio and battery use on an actual phone.

Apple references: [interactive widgets/Live Activities](https://developer.apple.com/documentation/widgetkit/adding-interactivity-to-widgets-and-live-activities), [LiveActivityIntent](https://developer.apple.com/documentation/appintents/liveactivityintent).

## Alarm maintenance

- `AlarmControlsPolicy.swift` owns duration and repeat timing. Both AlarmKit and the audio fallback pass the original manager and identifier. A nil duration means sustained ringing. A duration of zero skips audible scheduling and preserves notification delivery and history. Medtrum short-temp protection retains sustained ringing under both default and Off. Explicit timed overrides still apply.
- Glucose producers re-evaluate fresh evidence and retain condition state for priority and retraction. `TrioAlertManager` calls `HiroAlertThrottle.admit` under the occurrence lock after suppression checks. Only acceptance starts the clock. Stop deadlines survive restart. History files are unnecessary for this decision.
- Meal alarms are one-shot. Preserve the system ID while ringing. Build 56 loop repeats may finish under their original anchor. New loop outages only use the normal escalation steps.
- Run `python3 HiroExtensionsTests/run.py` and `python3 scripts/check_extension_boundaries.py`. The archive tests require macOS. Exercise host integration with the existing Hiro App test scope and verify both playback paths on iOS.

## Curve and recovery update

The two optional curves are implemented in PrivacyKit, with independently persisted display references (defaults4/10 and5, editable1–30). They preserve six real grid slots, disconnect gaps and use bounded monotone cubic segments. References and geometry never change samples or clinical alarms. Old bars, marker style and six palettes remain available.

The host serializes ActivityKit mutations across suspension points, updates active/stale activities in place, observes terminal states and retries foreground creation within a finite budget. Private expanded content lives below the camera, sharing a full-row recovery button with the lock-screen card. A compact/minimal system tap may still open the app; the recovery button is reached by long-pressing first. ActivityKit state and API completion do not prove renderer visibility.

Every newly issued alert carries an independent occurrence UUID through persistence, modal callbacks and notification userInfo. The protected journal separates observed triggers/deliveries, upcoming plans and cancelled/unverified records. Old records without delivery evidence remain unverified; elapsed time alone cannot turn a plan into a fired alert. Delivered notifications are captured before removal; exact OS receipts are distinct from stale timer callbacks. These local UUIDs and original content are never exported in diagnostic events.

Final review refinements: pending activity snapshots coalesce behind one suspended publication, with explicit lifecycle operations acting as ordering barriers. Legacy clamped bars are never reverse-engineered into raw curve values; the old bars remain until real slots arrive. Notification retirement is ordered per identifier: capture old receipt, remove old delivery, then register the latest queued plan. Exact system receipts remain evidence even if an in-flight delivery lands after retraction; stale timer callbacks do not. Retraction is displayed as ended/cancelled, not clinical recovery. The local delivered timestamp makes re-import idempotent, and no-op healthy checks emit no cancellation. Diagnostics retain at most4000 events with separate finite evidence reservations and exported coverage bounds, not a guarantee of complete history under arbitrary floods.

Live Activity presentation and lifecycle follow build 25. The manual tap-recovery intent and scheduled handoff are removed. Automatic source recovery remains configured by the background protection service.

### Focus and foreground behavior

The Focus window can cover day, night, both or neither. It follows the configured Trio day and night boundaries at the scheduled fire time. Both settings screens edit the same glucose alarm, with independent condition and Focus windows. Existing glucose flags map to all day or off. Device overrides use the catalog key, so recurring pump faults and new Tandem event numbers reuse the preference. Unset values inherit the configured tier. Sound must be enabled. The separate rapid trend directions, meal timer and data interruption reminder retain their previous channels until edited. The background reminder writer replaces or cancels its own AlarmKit request on a new glucose sample, confirmed warmup, privacy change or channel change. Failed scheduling falls back to an ordinary notification.

The named Stop and view action targets one occurrence. For a Live Activity continuation without a target the app requires one ringing system alarm and a matching open record. A plain foreground event has no tap identity. Check these separately on hardware with one alarm, two alarms, replaced alarms and the regular glucose widget.
