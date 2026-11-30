# Ottai activation lifetime write

User requested inclusion in the next update after learning the existing +days preference only changes local expiry checks. Implement directly under the user's execution instructions, without another approval round.

An explicit, default-off setting opts a fresh sensor into lifetime programming during activation. Snapshot the existing extra-day value. Request cloud-rated duration plus those days, capped at 30 days (the public research implementation's bound, not a claim of hardware support). No automatic negotiation, repeated lifetime trials, ended-sensor recovery, reset, OTA or destructive commands.

The current server-mediated activation has no local AES key. For the opted-in path only: validate the sensor, complete remote authentication without activation writes, bind to obtain that sensor's credentials, locally authenticate a fresh link, then write the coefficient frame, encrypted duration, RTC and activation command. Read the duration back before activation; require an exact match. Confirm command state 3 and duration again afterwards. A durable pending intent allows an interrupted operation to resume. State 3 may only be checked read-only for that same intent; state >= 4 is refused. Missing keys/readback/rejected durations are errors, never claimed success.

Persist the verified device duration independently of the original cloud-rated duration. Use it for lifecycle/display without adding extra days twice; preserve it across restore/calibration/server refresh. Retain the existing cloud-rated limit for host/closed-loop sample acceptance. Device acceptance of a duration is not validation of glucose accuracy beyond rated wear.

Default-off activation follows the existing path. No MicroTech activation is included. Maintain this implementation inside OttaiKit with a thin hiro preference UI.

Evidence: ctqvva/JugglucoNG at 82bc2fb7823be5dbce69c1f98c5d5a406112646c, OttaiBleManager.kt remote-auth then bind credential bootstrap and local AES maxActive write/readback. Implement from the protocol; do not copy GPL source. Real acceptance on V1.7.S2530.1 remains unverified.
