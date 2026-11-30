# Ottai activation lifetime implementation plan

> Execute inline with the executing-plans workflow; use an independent reviewer before release.

**Goal:** Explicitly program and verify new-sensor lifetime during activation, without weakening existing host glucose eligibility.
**Architecture:** OttaiKit owns protocol, pending intent and verified duration; HiroExtensions supplies a default-off preference. Keep the ordinary remote activation unchanged.
**Tech stack:** Swift, CoreBluetooth, existing CommonCrypto AES, Swift Testing, existing macOS CI.
**Spec:** ../specs/2026-11-30-ottai-activation-lifetime.md

- [ ] Add real-source standalone activation tests, observe a runtime RED for the missing lifetime behavior.
- [ ] Implement request bounds, encrypted writes, strict readback and lifecycle gates; verify GREEN including disconnect/retry/fault cases.
- [ ] Add remote-auth-only bootstrap, durable intent and local activation wiring; preserve normal activation.
- [ ] Persist verified duration, use it for display/lifecycle, retain rated host acceptance; add restore/metadata tests.
- [ ] Add default-off UI, accurate Chinese copy and diagnostic outcomes; update maintenance documentation.
- [ ] Independent review, full native App/driver tests and unchanged-package evidence, then existing single signed build/TestFlight release.

Focus: no writes to ended/ordinary active sensors; no success after unknown activation result; no secret logging; durable intent precedes writes; no duplicated local extension; server bootstrap rejection stops before activation; cloud-rated dosing limit unchanged.
