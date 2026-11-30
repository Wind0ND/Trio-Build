# Upstream sync and normal-log reduction

> Execution: Codex directly, as explicitly requested; preserve custom features independently. No additional design approval requested under the user's direct-execution instructions.

**Goal:** Merge official dev 1.0.2.100 into hiro 42, retain custom extensions, reduce repeated normal logs, and release after verified checks.

**Architecture:** Real merge with upstream ancestry retained. Keep custom packages, adapters, and test workflows distinct; document shared-file integration points. Apply a narrow log policy to identified repetitive success/status messages only, without changing persistence, pump communication, recovery evidence, alerts, or data freshness.

**Tech:** Swift/SwiftUI/CoreData, Xcode CI, existing internal TestFlight pipeline.

## Tasks

- [ ] Resolve .74→.100 merge, preserving independent hardware/custom packages and reconciling profiles, watch, alarms, privacy, and project membership.
- [ ] Preserve historical CoreData model versions; introduce a new current model combining upstream profiles with hiro provenance and dose audit fields. Verify migration from build42 data.
- [ ] Add failing tests for repetitive-success coalescing, state changes, periodic summaries, warning/error preservation, and recovery-evidence preservation. Implement the smallest isolated normal-log policy and hook only the evidenced sources.
- [ ] Record upstream/custom ownership and hashes of unchanged custom packages; verify import, profile activation/scheduling, automatic delivery guards, 120/128/144h, phone cancellation, journal concurrency, and background/privacy behavior.
- [ ] Run actual project CI (full app/device/algorithm/lifecycle/package tests and iOS builds). Fix failures; never count skipped cases as passed.
- [ ] Integrate tested source to maintained checkout; one signed build; inspect IPA, Apple processing, internal group availability and release metadata. Update handoff and release evidence.

## Review focus

- Profile switches must finish before capturing loop request context; deferred requests still require current verified context.
- Existing store migration must retain treatment/provenance/audit fields and include new profile entities.
- Meal reminder snooze exceptions must coexist with hiro critical/background reminder protection.
- No suppression of device errors, delivery commands, alarms, or raw evidence used for basal recovery.
- Log coalescing must use bounded state and emit outside its lock; avoid the lock inversion fixed in42.
