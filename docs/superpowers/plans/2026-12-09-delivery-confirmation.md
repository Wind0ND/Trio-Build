# Delivery confirmation and telemetry recovery

User authorized implementation and existing internal TestFlight publication on2026-12-09. Execute inline using executing-plans, with one final scoped reviewer. Reuse clean checkout on release/hiro54-delivery-confirmation-20261209, baseline2225ad2b4 (production53=d26fcb577).

## Agreed behavior

- Medtrum communication-related delivery uncertainty retains all existing delivery locks and reconciliation. Schedule the existing audible OS channel no later than10seconds after first observation; repeated callbacks/restart keep the same deadline. Verified fresh current-pump resolution cancels the pending alarm; stale/other-pump/uncertain snapshots cannot cancel. Explicit hardware alarms remain immediate. If durable scheduling/policy storage fails, fall back to existing immediate alarm, preserving error evidence. Keep existing sound/snooze settings and loop execution cadence.
- Own policy under HiroExtensions, use minimal APS/alert-manager/current-pump status hooks. Do not implement a second reconciliation engine or resend pump commands. Existing read/sync paths provide confirmation; receiving a normal packet alone is insufficient while driver's uncertainty remains.
- Telemetry only: assertion failure for typed invalidInput/invalidKey may invalidate that namespace, re-register and try assertion once. Transient/unknown errors preserve credentials and hourly backoff.403 stays sticky. No other authentication namespace changes and no warning suppression.

## Implementation / checks

- [ ] Native RED for persisted delivery window, duplicate/restart deadline, fresh resolution and one-shot attestation recovery. Use real Foundation production scaffolds; never release RED.
- [ ] Implement policies and App hooks; preserve exact occurrence and cancellation serialization. Add fresh-state/marker integration and typed DeviceCheck classification regressions to focused App tests.
- [ ] Verify actual scheduling failure/restart replay behavior, source membership, localization and neutral notes. Run changed native checks and focused actual Xcode tests with positive counts; no unrelated full suites.
- [ ] One final scoped review, fix material findings, build/upload once from the verified source, version-check actual executable bundles, inspect upload receipts and AppleVALID/existingTrioInternal readback.

## Evidence / rulings

- User logs53d26: Dec8 02:12:13 uncertain, confirmed0.3U at02:12:17; Dec8 04:52:31 uncertain, fresh packet04:52:34 but full basal recovery04:56:02. Do not promise both are suppressible within10seconds.
- Current device alarm producer is APSManager; its delayed critical flow already prearms UN and AlarmKit. Current-pump status callback rejects detached-pump updates. Reuse these contracts, no driver limit/algorithm changes.
- Current assertion catch only wraps and returns errors; typed invalid-key recovery will live only in TelemetryAttestor, preserving shared AppAttestClient consumers and403.
- Minimal native policy plus focused App integration are this release's checks. Phone behavior remains next acceptance stage; full unrelated regression deferred by user preference.
