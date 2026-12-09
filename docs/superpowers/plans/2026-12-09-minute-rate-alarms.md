# Minute-rate alarms and single-channel presentation implementation plan

> Execute inline with executing-plans; one fresh scoped review at the end. User approved design and explicitly authorized implementation/internal TestFlight on2026-12-09. No further approval needed.

**Goal:** Deliver build55 with minute-driven rapid rise/fall alarms, confirmed AlarmKit ownership without duplicate notifications/banners, a private recent-alert row and compact Home chart.
**Architecture:** Foundation policies and host adapters owned by HiroExtensions. Reuse PrivacyKit projection, existing alert journal, native AlarmKit pipeline and raw validated source callbacks. Do not copy driver algorithms, alter glucose persistence/filtering or loop cadence.
**Tech stack:** Swift/Foundation, SwiftUI, PrivacyKit, LoopKit, existing Mac Xcode CI.

## Confirmed design
- Rise/fall independently enabled, default0.20 mmol/L/min. Current source minute samples before5min acceptance, actual time differences. Four samples spanning about3min; at least2of3 intervals breach same-direction threshold, whole-window mean also breaches, newest interval same direction. No isolated spike, stale/backfill/replay, duplicate, invalid/simulated sample or cross-source/session mixing. Native5min sensors may evaluate at their real cadence without fabricated minute samples; minute-capable sources never wait for persistence/loop selection.
- Rate alarm uses AlarmKit, original bounded non-current-low sound policy; acknowledgement pauses its direction15min. New onset/severity never bypasses current-low protection. All settings under Extensions/Glucose alarms, no dosing behavior changes.
- AlarmKit success (not cached permission/return pending) owns presentation; same-occurrence UN/modal removed. Ineligible/failure falls back to UN/banner/audio. Delayed durable backup stays until successful system scheduling, fixed original deadline and cancellation generations preserved. Stop/retraction cannot revive stale work. Existing pump protections remain.
- External alarm title follows PrivacyKit neutralAttention+color, no glucose/type/rate. Home details only while active and viewing lock open; snapshots/lock cannot expose text. Reuse original journal, retain acknowledged/recovered latest observed event and link to history.
- Reserve one compact row immediately above Adjustment; physical chart shrinks by row's adaptive budget without small-screen overflow. Linear Y range uses tighter stepped bounds and necessary headroom, includes actual/visible forecast (never clips higher data). No nonlinear scale.

## Owners and hooks
New HiroExtensions/GlucoseRatePolicy.swift (pure samples/rate), GlucoseRateAlarms.swift (preferences/coordinator), GlucoseRateSettingsSection.swift, AlarmHandoff.swift, CompactChartPolicy.swift, RecentAlertRow.swift. Native tests in HiroExtensionsTests; necessary App integration tests in TrioTests. Extend existing PrivacyKit alarm-kind map only. Minimal hooks: FetchGlucoseManager before frequency filter/session reset, existing extension form, alert presentation/acknowledgement, Home row/bounds. Register exact PBX membership/localizations/FEATURES and focusedCI labels.

## Execution
- [ ] Add native failure cases/scaffolds; run actual Mac RED and preserve failures (never archive RED).
- [ ] Implement native policies and raw-source/state/settings hooks; verify native GREEN, current owner/freshness/cooldown behavior.
- [ ] Implement confirmed alarm handoff and private latest-row/compact chart; actual App tests for boundaries/privacy/current occurrence and members. Keep sound durations and54 delivery-confirmation behavior.
- [ ] One scoped reviewer; fix material findings. Minimum native+positive App checks, single signed archive/upload gated on exact App source, actual IPA executable metadata, AppleVALID/originalTrioInternal/autoNotify/bilingual readback. Phone acceptance remains next stage; unrelated full tests deferred.

## Baseline / rulings
Clean isolated C:/Users/Administrator/.codex/worktrees/hiro55-rate-alarms/repo branch release/hiro55-rate-alarms-20261209 atadfc941c2. Deployed54 source562876843; its21native+110App/0fail/0skip proof retained, no unchanged baseline rerun. Windows has no Xcode; use existing MacCI. No implementer agents, one final reviewer per skill. Existing120/128h lifecycle, 3min minimumloop, calculation/smoothing and source validity are unchanged.

Ruling: reserve32pt on compact screens (44pt on roomy ones) and share the original chart budget; keeping a10pt row would make it unreadable. The glucose pane minimum shrinks by that row only, so total dashboard height does not increase. Revised native budget expectations accordingly. RED31tests/11issues run48249061962 job148114647471 confirmed actual failures before implementation.

Ruling: single-occurrence AlarmKit success owns UN/banner presentation. Existing provider-driven .repeating plans keep their original OS repeating notification and timer semantics; no own production producer exists in this checkout, and all new rapid/current glucose alerts are immediate single events. Do not discard future repeats to remove a current banner. A delayed fallback reuses its original prearmed UN/modal and only starts fallback audio, never restarts the delay.

Final scoped review P2 verified in PluginSource metadata and fixed: rate owner now includes sessionStartDate/activationDate and transmitter identity, not just source. Added same-manager session replacement regression; remote sources without a declared cadence use actual callback timestamps. NativeGREEN31tests run48249514068/job148116146247 (f65828101),0.224sec. Final native checks will include changed PrivacyKit projection and updated boundary inputs.

Ruling: nominal driver cadence is a freshness hint, never a throttle on actual minute readings. Effective gap recognition adapts to observed intervals; added a minute stream with300s hint regression. Appcadc74b6f superseded before build; rerun final owning native policy and exact-source App checks.
