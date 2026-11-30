# AiDEX X direct CGM implementation plan

> Execute inline with executing-plans. Independent review before release.

**Goal:** Integrate an already-activated, separately selected AiDEX X sensor as a real CGM source.
**Architecture:** Protocol and transport in AiDEXKit; host LoopKit adapter and catalog wiring only. Keep the display-only probe separate.
**Spec:** ../specs/2026-11-30-aidex-direct.md
**Tech stack:** Swift, CoreBluetooth, CryptoKit/CommonCrypto, LoopKit, existing CI and TestFlight pipeline.

- [x] RED tests for native CRC/crypto/layout and durable sample timing; run on macOS.
- [x] Implement strict protocol/crypto/timing and obtain GREEN, including NIST vectors, altered CRC, configured sensor identity, duplicates, restore, stale timestamps and expiry. 851 package/iOS checks passed.
- [x] Native selected-sensor BLE connection, queued auth/read/notify and restoration/reconnect; no lifecycle/destructive writes. Hardware remains unverified.
- [x] Host CGM manager, normal setup/settings, secure per-sensor credentials and MicroTech catalog entry; Chinese UI and bounded diagnostics.
- [x] Exercise real adapter forwarding and device-switch boundaries. 37b full scheme:1533 passed,0 failed,44 pre-existing skipped, including161 Medtrum driver cases. Final discovery-source App check is separate and pending.
- [x] Investigate the post-warmup discovery report against public implementations. 40b RED:48 tests,2 expected assertions failed;593 GREEN:48 tests,0 failures and native iOS compile passed. Discovery delta review passed; exact hardware acceptance remains unverified.
- [x] Complete final593 full App/driver run46451095760 before release:1533 passed,0 failed,44 existing skipped, including161 Medtrum cases. Actual result bundle and source patch inspected.
- [ ] Review actual diff, integrate only verified source, signed build and actual IPA/Apple/internal-group verification.

Ottai activation lifetime request is retained separately and not yet implemented. Re-evaluate after the current urgent AiDEX work is functional.
