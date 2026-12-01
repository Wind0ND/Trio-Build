# GS1 extension implementation plan

> Execute inline using executing-plans; one whole-branch review at completion.

**Goal/spec:** User requested a saved GS1 experimental checkbox under Device Lifetime Extensions for future physical testing. Existing GS1 expectedLifetime is already used for session status (23d19h41m), while expiry displays 14d and sample publishing has no lifetime check. Make the optional software window coherent and explicit, default off. No sensor writes, activation, reset, or arbitrary extension days.

**Architecture:** A pure policy and persistent preference in the independent SibionicsCore own GS1 CN/EU/Hematonix eligibility. The manager uses the same selected lifetime for status, expiry, progress and publication. SwiftUI provides the single saved toggle. GS2/GS3 policies, data validation, freshness, deduplication, filtering and loop timing remain unchanged.

**Tech:** Swift, XCTest/Swift Testing, SwiftUI AppStorage, existing Xcode/macOS CI and TestFlight.

- [x] Add real-manager default-off regression to existing selected DeviceCatalogTests. Initial baseline App build remained unfinished and is superseded by final-source App verification; it is not a runtime RED or pass. Native GS1 policy RED on cdd964936 executed256 tests,11 expected assertions failed (run46562581456/job142353525808).
- [x] Add/implement pure lifetime preference/policy tests for defaults, persistence, GS1 boundary, unsupported models and stale/future data. Wire manager and central settings, preserving pipeline accumulation while refusing ineligible publication.
- [ ] Verify native Sibionics suite and actual App CGM suite, positive executed counts. Verify unrelated owning sources unchanged against build46. One final review; no redundant unaffected checks.
- [ ] Promote tested source, run normal signed archive/upload once; verify executable bundle versions, translated strings, source SHA and Apple internal-group availability. Record actual commands, exit codes, limitations and device-test steps.

**Review focus:** Live switch off after 14d; 14d/exact-cap edges; no-start sessions; confirmed device terminal state; queued samples/future or stale glucose; no mutation of existing sensor parameters.

**Physical limitation:** Fixed software cap is not proof of hardware endurance or fresh sensing. GS3 remains unsupported. No firmware lifetime command has been identified for GS1.

## User addition: bright blue pulse history

User requested pulse simulated SMB injection dots match SMB bright blue in history. Normal temporary/scheduled basal dots stay pale blue. Existing history does not store correction-pulse provenance; do not infer it from minutes/rates/current dosing mode. Remember explicit valid `MedtrumShortTempBasal` automatic correction command IDs (`pulseBudget` present) in the independent lifecycle module from locked manager raw-state snapshots, mark matching incoming temp-basal records in the existing note metadata, and use that marker for dot color. Companion/manual intents are excluded. No pump command, schedule, accounting, Core Data schema, or sync identifier changes. Unidentified older rows retain their old color.

- [x] Observe native runtime RED with no-op display provenance API (46 tests,5 expected failures), implement bounded persisted ID ownership and tests. Native GREEN on4279261d5:46 tests,0 failures, run46561776862/job142350763493.
- [x] Wire existing state-update and pump-event storage to display metadata, plus one history dot-color expression. Actual App persistence assertions and final integration build remain pending.

## Whole-branch review fix pass

The single review of c2e2d3ffb found two Important integration issues. Fixed in one pass: GS1 selected expiry now arms a quiet-stream deadline and validity transitions notify observers independently of sample output; preference changes rearm it, with writer-thread notifications queued before entering the manager lock. Actual App regression waits for an expiry callback without any sensor packet. Pulse intake now captures the reporting Medtrum locked raw-state snapshot before its asynchronous storage task, avoiding the main-queue state-notification race. Native expiry scaffold RED on5d4e38769 ran257 tests with3 expected deadline assertions failing (run46564815050/job142361006458). Final GREEN checks remain required; no second whole-branch review is requested.
