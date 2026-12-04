# Extension settings and bundled logs

> Execute inline with executing-plans; the user specified four changes and authorized direct internal testing after minimal validation. Reuse the clean current checkout on release/hiro53-extension-export-20261204. One final scoped review, no implementation delegation.

**Goal:** Correct saved pattern-lock display and missing Chinese text, export chosen diagnostics/logs in one ZIP for one time window, and shorten two extension titles.

**Architecture:** Keep credentials in the existing PrivacyVault and initialize/resync the settings draft from its saved method. Keep log collection/redaction in LogExport. Own the export form and archive lifecycle under HiroExtensions; preserve existing single-log callers and filenames. Do not change alarm, dosing, sensor, or lock authentication policy.

**Tech:** Existing SwiftUI, Foundation NSFileCoordinator ZIP, Swift Testing, native macOS CI and focused actual App tests.

**Design / approaches:** Reuse the existing log writers and ZIP mechanism, extending them to a shared explicit DateInterval. Reimplementing log stores or a second compression library would duplicate maintained behavior. The new form defaults to diagnostics plus Trio logs, also offers pump and CGM files, and supports 24 hours / 3 days / 7 days / custom start and end within the existing seven-day export window. Empty selections and invalid windows cannot export. Every selected file uses the same window. Existing redaction remains. One ZIP is shared and discarded only after sharing closes; generation failures remain visible.

## Work and checks

- [x] RED: add Foundation archive API scaffold and real ZIP tests (multiple entries, contents and failure cleanup); run actual native assertions before implementation. Reuse existing extension-policy harness.
- [x] Implement HiroLogArchive.makeFile(write:) and discard; have LogExport delegate packing, retaining single-kind compatibility. Add makeFile([Kind], window:) and writeLogs([Kind], window:into:) with deduplication, shared-window validation and real underlying writers.
- [x] Add actual App regressions to LogExportTests: combined selected files, exact custom window, deselected content, deduplication, empty/zero window rejection and retained redaction. Include this existing test file in the current focused hiro membership and execution, preserving all existing tests and gates.
- [x] Fix PrivacySettingsView initial/on-appear/on-dismiss method from the saved vault, without writing an unconfirmed draft. Translate numeric PIN wording and visible English on affected extension/lock pages. Rename visible titles and search to Glucose alarms / Lifetime extensions; keep route IDs and preference keys.
- [x] Add HiroLogExportSettingsView selection/range/share/error lifecycle, wire Extensions, register actual App source membership, update ownership docs. Verify strings, PBX, boundary checks, metadata and exact changed scope.
- [x] Actual native GREEN and focused Xcode build/test with positive count; one final review and material fixes. No unrelated native/algorithm suite repetition.
- [x] User-added scope: meal reminder must not occupy Dynamic Island while waiting. Replace its timer/countdown presentation with an alert-only fixed-date alarm, following existing CriticalAlertAlarmScheduler. Preserve time, sound, cancellation/privacy and pre-iOS26 fallback. Include the existing meal scheduling/privacy cases and their real SpyAlertManager source; actual waiting UI remains a phone check.
- [x] Build53 from exact verified source, check actual executable versions, upload once, inspect receipt/buildUploads and read back VALID / Trio Internal / neutral bilingual notes. Update project delivery records. Phone verification follows publication.

## Review focus

- Reopening or cancelling credential setup must display the saved method, without claiming a draft has been saved.
- All archive entries use the identical start/end; diagnostics-only retains its isolation and redaction.
- Share sheet construction follows completed file generation; cancelling/dismissing does not orphan files or start a second export.
- Single-kind upstream callers keep names and contents; selected ZIP entries are unique and unselected sources stay out of the archive.
- Preserve actual App/Watch source membership and existing scoped test evidence/gates; no zero-test or compiler-only success claims.

## Ledger

- Baseline c6dbb6360d8536ec7d39237ddd25aff0d721bfda (build52). Actual App run47236358209 passed70 tests/0fail/0skip; artifact15790639138. Archive47236504893 succeeded; Apple52 VALID/IN_BETA_TESTING and Trio Internal verified. This supersedes earlier pending-read records.
- Root cause: PrivacySettingsView stored its draft as @State .pin, while the saved PrivacyVault.method was never loaded into that draft. The selected credential itself is intact.
- Ruling: keep work in the existing clean checkout/new release branch — these are scoped settings/export changes, no risky refactor needing a new worktree.
- Ruling: do not add tests that mirror a SwiftUI State initializer or Chinese text. Use real archive/content/window regressions plus actual iOS compilation; settings display is a phone check.
- Native RED run47249257643/job144760450297 built15tests,14passed/1failed with2issues,exit1: real assertion found a folder rather than a ZIP; attempted data read then confirmed it was a directory. No RED artifact was released. Native GREEN run47249756117 sourcebcb2cfce7 pending.
- User added meal reminder scope during implementation. The owning service uses AlarmConfiguration.timer plus Countdown presentation. Apple's schedule documentation and the existing critical-alert caller confirm an alert-only fixed schedule retains the due alarm without pre-alert countdown UI. No new setting or extra alarm path is needed.

- Native first GREEN run47249756117/job144762172435 failed15tests/1issue,exit1 solely because the test concatenated ZIP entries in an assumed order. Actual ZIP creation/decompression succeeded and contents were reversed. Corrected the test to unzip each named entry and compare its exact contents independently; no production bypass or weakened content assertion. Final native run will verify corrected tests and all final boundary inputs.

## Completed verification

Production source d26fcb577452019af2334497f524339ad396fc12 delivered as1.0.2(53). Native15 passed (47250688469; actual native/boundary inputs unchanged after5d13). Focused App47250916823 passed89/0failed/0skipped,10suites,7.078s; artifact15803688536 includes rawlogs,summary,sourcepatch and actualtestedproject. Signed archive47251049077 passed, same-source test gate passed, actualIPA43executable bundles version-checkexit0, upload and processing succeeded. Apple53 f742eae4-a739-419a-a84f-79a2378735e8 VALID/IN_BETA_TESTING,existingTrioInternal,autoNotifytrue,bilingualnotesverified. Upload record COMPLETE with noerrors;90725 is the existing April2027 SDK requirement, not current rejection.

One final scoped review found noCritical/Important; stale custom range upper bound Minor fixed in d26. Phone acceptance remains user's next step; unrelated full regression deferred by request. Final evidence F:/Codex/2026-12-02/f-codex-projects-trio-hiro/work/hiro53-release-verification.json and outputs/hiro-build53-扩展设置与合并日志导出-20261204.md. This closure is documentation only; it does not change the deployed source or require another build.
