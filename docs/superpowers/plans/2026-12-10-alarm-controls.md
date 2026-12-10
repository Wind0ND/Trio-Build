# Unified alarm timing and history navigation

> Execute inline with executing-plans, TDD and one final fresh scoped review. Explicit user动手2026-12-10; existing internal TestFlight publishing after minimum checks remains authorized.

Goal: Every Trio alarm category can independently choose a timed ring or untilStop, and a stop-to-realert interval; foreground banners defaultoff; notification/Open alarm/recent-row routes use the existing protected alert history. Preserve original defaults when no override exists, hide private text outside an active/unlocked app, and do not modify dose/loop/CGM selection.

Owners: new Foundation HiroExtensions/AlarmControlsPolicy.swift, native settings HiroExtensions/AlarmControlsSettingsView.swift, App bridge/intents HiroExtensions/AlarmControlsIntegration.swift. Existing journal/navigation remain owners, no duplicate history/storage or upstream alarm-model copies. Existing isolated worktree reused on release/hiro56-alarm-controls-20261210, clean55base5c56c7e47. Baseline119App+32policy+13privacy proof retained. No unrelated full-suite rerun.

Contracts:
- Inherit mode preserves old6–30s bursts/current-low or protected untilStop/default15min pauses. Explicit settings add timedseconds/untilStop and custom pause minutes. Settings affect subsequent starts/stops. A passive audio timeout is not acknowledgement or evidence of device recovery.
- Low/urgentLow share the existing durable pause, including custom durations, so severity changes do not bypass it. Other events use scoped per-alert pauses; protected short-temp command readiness and first guard deadlines stay unchanged while follow-up reminder spacing is configurable.
- Re-alert requires a still-current source condition or unfinished explicit meal reminder, never a stale historical record; source callbacks/recovery close it. Existing one-shot meal semantics remain unless repeat is explicitly configured. Normal notification-only sounds remain governed by iOS; the duration setting controls actual AlarmKit/audio alarms, not arbitrary system notification sound length.
- Notification defaulttap/Open intent navigate only. Stop keeps generation/occurrence validation and does not navigate. Navigation buffers coldstart without constructing the APS graph; record focus is optional, not a new detail page. Background/view-lock renders no original content.
- Disabling frontend banners hides both app banners and UNforeground.banner while preserving timers, audio, OSbackup delivery, original journal and quiet acknowledgement actions.

- [x] Add minimal Foundation scaffolds and meaningful native RED for mapping, inheritance, custom ring/pause, keyed stale/expired cooldowns, shared-low custom limits and banner-only display policy.
- [x] Implement policy/settings, actual alarm/audio/guard/meal adapters and per-source interval hooks with defaults compatible. Add new Stop action while retaining old serialized actions, safe history/Open routing and focused row UI.
- [x] Actual nativeGREEN + affected privacy checks; focused actual App test/positive counts and exact real PBX/resources. One final scoped reviewer, fix substantive findings.
- [x] Single signed archive/upload gated on exact App source, actual executable bundle versions, receipt/AppleVALID/originalTrioInternal/notes readback. Preserve worktree and update maintenance/verification records. Phone acceptance deferred.

Delivered hiro 1.0.2(56): source81799cc91f953104ce2987fdfe09d34df30f3033; App48395739728 actual144/0fail/0skip, native48379081127 actual41+13 privacy passed (unchanged owning inputs), archive48396089746 success with43 executable bundles. Apple f98becb7-ed3b-42ab-85bf-406d5578ae50 VALID/IN_BETA_TESTING in original Trio Internal, notes/autoNotify read back. Phone acceptance pending. Documentation-only handoff does not change deployed source. Canonical records: F:/Codex/projects/Trio-hiro/HANDOVER.md and work/session-20261202-build56/hiro56-release-verification.json.
