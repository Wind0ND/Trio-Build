# Delivery confirmation and telemetry recovery

User authorized implementation and existing internal TestFlight publication on2026-12-09. Execute inline using executing-plans, with one final scoped reviewer. Reuse clean checkout on release/hiro54-delivery-confirmation-20261209, baseline2225ad2b4 (production53=d26fcb577).

## Agreed behavior

- Medtrum communication-related delivery uncertainty retains all existing delivery locks and reconciliation. Schedule the existing audible OS channel no later than10seconds after first observation; repeated callbacks/restart keep the same deadline. Verified fresh current-pump resolution cancels the pending alarm; stale/other-pump/uncertain snapshots cannot cancel. Explicit hardware alarms remain immediate. If durable scheduling/policy storage fails, fall back to existing immediate alarm, preserving error evidence. Keep existing sound/snooze settings and loop execution cadence.
- Own policy under HiroExtensions, use minimal APS/alert-manager/current-pump status hooks. Do not implement a second reconciliation engine or resend pump commands. Existing read/sync paths provide confirmation; receiving a normal packet alone is insufficient while driver's uncertainty remains.
- Telemetry only: assertion failure for typed invalidInput/invalidKey may invalidate that namespace, re-register and try assertion once. Transient/unknown errors preserve credentials and hourly backoff.403 stays sticky. No other authentication namespace changes and no warning suppression.

## Implementation / checks

- [x] Native RED for persisted delivery window, duplicate/restart deadline, fresh resolution and one-shot attestation recovery. Use real Foundation production scaffolds; never release RED.
- [x] Implement policies and App hooks; preserve exact occurrence and cancellation serialization. Add fresh-state/marker integration and typed DeviceCheck classification regressions to focused App tests.
- [x] Verify actual scheduling failure/restart replay behavior, source membership, localization and neutral notes. Run changed native checks and focused actual Xcode tests with positive counts; no unrelated full suites.
- [x] One final scoped review, fix material findings, build/upload once from the verified source, version-check actual executable bundles, inspect upload receipts and AppleVALID/existingTrioInternal readback.

## Evidence / rulings

- User logs53d26: Dec8 02:12:13 uncertain, confirmed0.3U at02:12:17; Dec8 04:52:31 uncertain, fresh packet04:52:34 but full basal recovery04:56:02. Do not promise both are suppressible within10seconds.
- Current device alarm producer is APSManager; its delayed critical flow already prearms UN and AlarmKit. Current-pump status callback rejects detached-pump updates. Reuse these contracts, no driver limit/algorithm changes.
- Current assertion catch only wraps and returns errors; typed invalid-key recovery will live only in TelemetryAttestor, preserving shared AppAttestClient consumers and403.
- Minimal native policy plus focused App integration are this release's checks. Phone behavior remains next acceptance stage; full unrelated regression deferred by user preference.

## Completion evidence

- Released application source562876843e2868122de86d3f87645856cae1b780; subsequent plan-only commit does not change deployed code.
- Native RED48185844758:21 tests/7 expected issues; final native48188333382:21 passed. All native/boundary owning inputs unchanged fromd47f10f1f through released source, verified by stage script.
- One scoped final review completed; fixed queued-error observation time, detached/inoperable guards, pre/post-issue fresh reconciliation and UI clear guard. Superseded App runs48188328191/48188432751 canceled, not counted as passes.
- Actual App48188491824:110 passed/0failed/0skipped,13suites,22.177sec; artifact16233940204. Actual Mac PBX compiles all three new sources once; changed/legacy regression labels verified.
- Signed archive/upload48188586270 success. Actual IPA43 executable bundles verified; receipt2026-12-09T00:41:37Z. Apple54 id84dbede4-b65f-4fb3-858e-23f49f51aa4c VALID/IN_BETA_TESTING, original Trio Internal group, autoNotify and en-US/zh-Hans notes readback verified. Nonblocking SDK90725 future requirement recorded.
- Phone acceptance pending. User deferred unrelated full suites until stage close; no full-suite claim.
