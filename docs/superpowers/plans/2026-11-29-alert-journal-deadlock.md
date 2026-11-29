# Alert journal deadlock repair

Goal: eliminate the exact two-thread lock cycle in build41 reports at17:11 and17:21 on2026-11-29; preserve alerts, journal and delivery protections. Independently investigate both reported CGM reminders without treating live BLE arrivals as accepted glucose.

Evidence: matching release dSYM UUID77a83957-b287-3eff-bab0-6d687ab81fe7. Main thread: HiroAlertJournalView.reload → AlertJournalRepository.unavailable → recursive mutex. Worker: NotLoopingMonitor → recordIssued → HiroAlertJournal.issue/update → DiagnosticEventStore/UserDefaults notification → SwiftUI Update lock. The same journal source exists in build39; intermittent earlier success does not exclude it.

Design: retain synchronous journal mutations and persistence. Queue only bounded diagnostic emission onto main, like the existing journal changed notification, so journal transactions never synchronously enter SwiftUI's UserDefaults observer while holding the repository lock. Keep pending mutations and diagnostics on protected-data retry. Provide an injected repository/diagnostic sink to test the real app bridge without touching user files.

- [ ] Add app bridge concurrency tests and neutral injection seam; run against synchronous diagnostic emission and observe lock-probe failure.
- [ ] Queue diagnostics, rerun those tests plus alert navigation, reminder and diagnostics regressions; compile the app with Xcode26.5 on macOS.
- [ ] KeepAlive: retain six-minute stale-data/recovery and dosing guards; schedule notification atmax(deadline+5s,snoozeUntil) so the normal grid arriving1–2s after the boundary can replace it. Real gaps still notify at6m5s, and a longer snooze expires at its original time. Old-code replay tests failed as expected in46248149785 (28tests,2failures); PrivacyKit43passed.
- [ ] Review exact diff, record real command exits/logs and remaining device limits. No TestFlight publication in this task unless requested.

Execution: Codex inline. Independent worktree fix/journal-deadlock-cgm-20261129. Do not merge build40 or roll back the120h/144h policy. No speculative clinical changes.
