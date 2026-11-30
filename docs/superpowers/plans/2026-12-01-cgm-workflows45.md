# CGM workflows 45

User authorization: start implementation now, use the existing Ottai glucose processing approach; small checks before TestFlight, device feedback before broad testing. This supersedes the old full-regression-first step in the Ottai plan. Research is complete in F:/Codex/projects/Trio/work/cgm-lifetime-research-20261201.

## Binding scope

- Preserve GlucoseStorage/FetchGlucoseManager filter, smoothing, algorithm cadence and pump protections. All CGMs flow through the existing PluginSource route, as Ottai does.
- Complete AiDEX activation/onboarding/use plus nearby BLE selection; retain build44 protocol fixes, existing configured manager identity and active sensor session. No automatic reset on reconnect.
- Port JetFoxy SibionicsKit 50ec3eaf and its core/UI with MIT and vendor notices into new HiroSibionicsKit directory/product namespace to avoid Windows case collision with existing SiBionicsKit probe package. Full onboarding/activation/use, nearby BLE list, QR/photo/manual entry, persisted manager restore and deletion. Do not claim GS3 V3 supported by legacy code.
- Ottai remains user-owned. Implement existing approved activation-lifetime spec with explicit default-off target, durable intent, authenticated exact duration readback before activation; no resets, no active/ended sensor rewrites. Preserve cloud-rated eligibility and ordinary activation path.
- No unverified microtech/sibionics lifetime write or automatic reset in standard activation. User subsequently explicitly requested an AiDEX lifetime experiment: separate default-off original-table read, supported 168-byte DP only, change bytes4..7 seconds only, serialized authenticated 0x30 chunks, full 0x31 byte-for-byte readback and retained clock check. No F3/F0/20 from this experiment; no host acceptance relaxation. Firmware adoption remains device-test evidence, not a UI promise. No SiBionics arbitrary-day write was discovered.
- Never log credentials/raw identifiers; no fixed personal serial.

## Work and ownership

1. AiDEX task: AiDEXKit/**, Trio/Sources/APS/CGM/AiDEX/**, TrioTests/AiDEXCGMIntegrationTests.swift. Add nearby BLE discovery and explicit new activation; active connect read-only; warmup retained. Meaningful protocol lifecycle tests. Report exact tests needed; root runs remote checks.
2. Sibionics task: HiroSibionicsKit/** only. Import independent full kit/core/UI, rename framework imports, include Xcode project and standalone core tests. Provide SibionicsCGMManager CGMManagerUI and delegate data route; root wires catalog/workspace. Disable automatic reset default. Match LoopKit protocol in this checkout. Report exact product/class identifiers.
3. Ottai task: OttaiKit/** and dedicated Ottai activation test package if needed; follow 2026-11-30-ottai-activation-lifetime spec. Root owns shared settings unless task supplies self-contained onboarding UI. Tests exercise accepted/rejected readback, active sensor no-write, resume.
4. Root integration: DeviceCatalog, PluginSource, Home sensor summaries if necessary, pbxproj/workspace, scoped CI, release metadata, maintenance docs. No shared filtering changes. Consolidated targeted protocol tests + iOS compilation/App signed build, one independent final review, existing TestFlight release with exact IPA and Apple group verification.

No broad App suite before user device feedback; required signed App archive is still a compilation gate. No duplicate signed uploads. No per-task review multiplication; one branch review after integration. Workers must not commit, push, spawn agents, or run CI; disjoint file ownership permits parallel implementation via dispatching-parallel-agents skill.
