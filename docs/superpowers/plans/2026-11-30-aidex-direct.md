# AiDEX X direct CGM implementation plan

> Execute inline with executing-plans. Independent review before release.

**Goal:** Integrate an already-activated, separately selected AiDEX X sensor as a real CGM source.
**Architecture:** Protocol and transport in AiDEXKit; host LoopKit adapter and catalog wiring only. Keep the display-only probe separate.
**Spec:** ../specs/2026-11-30-aidex-direct.md
**Tech stack:** Swift, CoreBluetooth, CryptoKit/CommonCrypto, LoopKit, existing CI and TestFlight pipeline.

- [x] RED tests for native CRC/crypto/layout and durable sample timing; run on macOS.
- [x] Implement strict protocol/crypto/timing and obtain GREEN, including NIST vectors, altered CRC, configured sensor identity, duplicates, restore and stale timestamps. Added expiry case is awaiting final 851 CI.
- [x] Native selected-sensor BLE connection, queued auth/read/notify and restoration/reconnect; no lifecycle/destructive writes. f694 package/iOS compile passed; hardware remains unverified.
- [x] Host CGM manager, normal setup/settings, secure per-sensor credentials and MicroTech catalog entry; Chinese UI and bounded diagnostics. 851 full App compiled; regression running.
- [ ] Exercise real adapter forwarding and device-switch boundaries; build native App/driver suite and package/iOS checks.
- [ ] Review actual diff, integrate only verified source, signed build and actual IPA/Apple/internal-group verification.

Ottai activation lifetime request is retained separately and not yet implemented. Re-evaluate after the current urgent AiDEX work is functional.
