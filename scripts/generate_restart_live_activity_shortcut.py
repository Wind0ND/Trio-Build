#!/usr/bin/env python3
"""Generate an unsigned iOS .shortcut binary plist invoking hiro's RestartLiveActivityIntent."""
import argparse
from pathlib import Path
import plistlib
import sys

BUNDLE_ID = "org.nightscout.XNQ2G4LV3R.trio"
TEAM_ID = "XNQ2G4LV3R"
APP_NAME = "hiro"
INTENT_ID = "RestartLiveActivityIntent"
ACTION_ID = f"{BUNDLE_ID}.{INTENT_ID}"
ACTION_UUID = "A1B2C3D4-5678-4A9B-8C0D-1234567890AB"


def build_shortcut() -> dict:
    return {
        "WFWorkflowActions": [
            {
                "WFWorkflowActionIdentifier": ACTION_ID,
                "WFWorkflowActionParameters": {
                    "UUID": ACTION_UUID,
                    "AppIntentDescriptor": {
                        "AppIntentIdentifier": INTENT_ID,
                        "BundleIdentifier": BUNDLE_ID,
                        "Name": APP_NAME,
                        "TeamIdentifier": TEAM_ID,
                    },
                },
            }
        ],
        "WFWorkflowClientVersion": "2612.0.4",
        "WFWorkflowHasOutputFallback": False,
        "WFWorkflowHasShortcutInputVariables": False,
        "WFWorkflowIcon": {
            "WFWorkflowIconGlyphNumber": 61440,
            "WFWorkflowIconStartColor": 4282601983,
        },
        "WFWorkflowImportQuestions": [],
        "WFWorkflowInputContentItemClasses": [],
        "WFWorkflowMinimumClientVersion": 900,
        "WFWorkflowMinimumClientVersionString": "900",
        "WFWorkflowOutputContentItemClasses": [],
        "WFWorkflowTypes": [],
    }


def verify_shortcut(path: Path) -> None:
    raw = path.read_bytes()
    assert raw.startswith(b"bplist00"), f"Expected binary plist header, got {raw[:8]!r}"
    loaded = plistlib.loads(raw)
    actions = loaded.get("WFWorkflowActions", [])
    assert len(actions) == 1, f"Expected 1 action, got {len(actions)}"
    action = actions[0]
    assert action.get("WFWorkflowActionIdentifier") == ACTION_ID
    desc = action.get("WFWorkflowActionParameters", {}).get("AppIntentDescriptor", {})
    assert desc.get("BundleIdentifier") == BUNDLE_ID
    assert desc.get("TeamIdentifier") == TEAM_ID
    assert desc.get("Name") == APP_NAME
    assert desc.get("AppIntentIdentifier") == INTENT_ID


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", required=True, help="Output .shortcut path")
    parser.add_argument("--verify", action="store_true", help="Re-read and verify written binary plist")
    args = parser.parse_args()

    out = Path(args.output)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(plistlib.dumps(build_shortcut(), fmt=plistlib.FMT_BINARY))

    if args.verify:
        verify_shortcut(out)
    print(f"Wrote {out} ({out.stat().st_size} bytes)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
