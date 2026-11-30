# AiDEX X direct CGM integration

User now has an activated AiDEX X / previously recorded GX-01S second-generation sensor and explicitly requires normal closed-loop input, not a display-only probe. Each new sensor is configured by scanning or entering its own serial. Never hardcode the user's identifier in source, tests or diagnostics.

AiDEXKit owns protocol, native encrypted GATT connection, reconnection and durable timing/duplicate state. A thin host adapter implements LoopKit CGMManagerUI and a MicroTech catalog entry. Leave the existing foreground probe available as diagnostics. Ordinary CGM alerts, freshness and automatic-delivery protections remain enabled.

Use the published F001 challenge / PAIR, F002 BOND (AES-CFB128 and CRC8), encrypted F002 read commands and F003 notifications. Validate CRC16, explicitly recognized glucose layouts/scaling, bounds and the sensor's session start time before forwarding. No guessed offsets, raw-current conversion, unknown-opcode fallback, reset, unpair, activation, calibration or lifetime writes. Unsupported/dynamic authentication is an explicit failure.

Use CoreBluetooth central restoration, persisted selected peripheral identity and serial, reconnect only the chosen sensor, and characteristic notifications for background wake. Pass actual sample timestamps derived from validated device metadata and elapsed minutes. Persist the accepted minute watermark; repeated/regressing/stale frames do not advance freshness or trigger another loop. Keep heartbeat capability truthful to the native connection, not passive scanning.

The user has activated this sensor in the official app. Do not restart it. Exact hardware acceptance and background reception need user's device logs after the signed build; simulator/constructed protocol tests are not a physical validation.

Protocol evidence: local work/aidex-research; ctqvva/JugglucoNG 82bc2fb7823be5dbce69c1f98c5d5a406112646c native AiDEX files; Arrow36/aidex-x-linx-ble-reader; Apple Core Bluetooth background processing guide. Implement protocol independently; don't copy unlicensed iGlucco or GPL driver source.
