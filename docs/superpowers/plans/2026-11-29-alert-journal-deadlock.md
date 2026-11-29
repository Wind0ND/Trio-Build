# Alert journal deadlock repair

Goal: eliminate the exact two-thread lock cycle in build41 reports at17:11 and17:21 on2026-11-29; preserve alerts, journal and delivery protections. Independently investigate both reported CGM reminders without treating live BLE arrivals as accepted glucose.

Evidence: matching release dSYM UUID77a83957-b287-3eff-bab0-6d687ab81fe7. Main thread: HiroAlertJournalView.reload → AlertJournalRepository.unavailable → recursive mutex. Worker: NotLoopingMonitor → recordIssued → HiroAlertJournal.issue/update → DiagnosticEventStore/UserDefaults notification → SwiftUI Update lock. The same journal source exists in build39; intermittent earlier success does not exclude it.

Design: retain synchronous journal mutations and persistence. Queue only bounded diagnostic emission onto main, like the existing journal changed notification, so journal transactions never synchronously enter SwiftUI's UserDefaults observer while holding the repository lock. Keep pending mutations and diagnostics on protected-data retry. Provide an injected repository/diagnostic sink to test the real app bridge without touching user files.

- [x] Add app bridge concurrency tests and neutral injection seam; native iOS RED46247912108 executed2tests/2expected lock-order failures,0skips. Standalone real bridge RED46249419897 failed the same2assertions.
- [x] Queue diagnostics and compile/test the full app with Xcode26.5. GREEN46249627538:1060passed,0failed,44skipped (opt-in stress/performance and intentional empty Tandem alert table). Both new lock-order tests actually passed. No skipped test is counted as passed.
- [x] KeepAlive: retain six-minute stale-data/recovery and dosing guards; schedule notification atmax(deadline+5s,snoozeUntil) so the normal grid arriving1–2s after the boundary can replace it. Real gaps still notify at6m5s, and a longer snooze expires at its original time. RED46248149785 failed2newtests; GREEN46248349929 passedKeepAlive28/Privacy43 and bothiOSmodulebuilds.
- [x] Independent review found no actionable P1/P2 issues. Raw logs, summaries and source/hash proof are in work/journal-deadlock-20261129. Device acceptance and independent Ottai/BLE causes remain unproven. No TestFlight publication in this task unless requested.

Final tested production source: b6acd50c383dc017c80b84145926689c4da834c0. Standalone real bridge GREEN46249627590:2tests passed,0issues; native fullApp GREEN46249627538 success, xcodebuild exit0. Initial standalone harness omitted the real AlertUserInfoKey dependency (compile error46249318844), corrected by copying that enum from its owning source; not counted as a behavioral RED. No further clinical or transport behavior changed.

Execution: Codex inline. Independent worktree fix/journal-deadlock-cgm-20261129. Do not merge build40 or roll back the120h/144h policy. No speculative clinical changes.
