# Build 46: CGM details and activation preferences

User authorized implementation, small validation and automatic release to the existing internal TestFlight group. No design approval round or broad regression before physical testing.

1. AiDEXKit: bounded actual-reading history; persistent activation-only lifetime preference; extend the existing activation policy so an authenticated empty clock can request parameter preparation before activation. Preserve original DP, require all ACKs/full matching readback and another empty clock. Save preparation attempt before writes; interrupted attempts never silently replay. Active sessions and reconnects never write lifetime.
2. Host AiDEX settings: five recent readings with time/value/rate/trend and an expandable full list; keep raw samples distinct from the unchanged host filter/loop cadence. Remove manual live-session lifetime controls.
3. HiroExtensions: central persistent toggle and extra days for AiDEX and Ottai. Preserve existing Ottai days. Ottai onboarding consumes the saved preference instead of its transient toggle. Do not claim unsupported SiB lifetime writing.
4. Translate activation, central settings and new reading UI in the owning bundles. Preserve existing vendor resources and build configuration.
5. Focused protocol/state tests and required actual iOS build/app checks, one whole-change review; fix important findings once. Fresh signed build 46, inspect all executable bundle versions and Chinese resources, then verify Apple validity/internal group. Preserve failed evidence and report the actual outcome.

Scope: AiDEXKit source/tests, host AiDEX adapter/views, HiroExtensions settings, Ottai onboarding/lifetime preference source/tests, relevant localization catalogs and release metadata. Existing pump, alarms, main glucose filter and loop cadence remain unchanged.

Ledger: 45 nearby discovery/reconnect confirmed working by user. Screenshot requests Ottai-style recent-reading rows. Reuse clean isolated worktree, branch feat/cgm-activation-settings46-20261201; canonical remains delivered 45 until verification.
