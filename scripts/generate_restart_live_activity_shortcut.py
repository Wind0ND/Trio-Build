#!/usr/bin/env python3
"""Generate an unsigned iOS .shortcut binary plist invoking hiro's RestartLiveActivityIntent."""
import argparse
import os
from pathlib import Path
import plistlib
import sys

DEFAULT_TEAM_ID = "XNQ2G4LV3R"
DEFAULT_BUNDLE_ID = f"org.nightscout.{DEFAULT_TEAM_ID}.trio"
DEFAULT_APP_NAME = "hiro"
INTENT_ID = "RestartLiveActivityIntent"
ACTION_UUID = "A1B2C3D4-5678-4A9B-8C0D-1234567890AB"


def resolve_identifiers(team_id: str | None = None, bundle_id: str | None = None, app_name: str | None = None) -> tuple[str, str, str, str]:
    resolved_team = (team_id or os.environ.get("TEAM_ID") or os.environ.get("TEAMID") or DEFAULT_TEAM_ID).strip()
    resolved_bundle = (bundle_id or os.environ.get("BUNDLE_ID") or f"org.nightscout.{resolved_team}.trio").strip()
    resolved_app = (app_name or os.environ.get("APP_NAME") or DEFAULT_APP_NAME).strip()
    return resolved_team, resolved_bundle, resolved_app, f"{resolved_bundle}.{INTENT_ID}"


def build_shortcut(team_id: str | None = None, bundle_id: str | None = None, app_name: str | None = None) -> dict:
    resolved_team, resolved_bundle, resolved_app, action_id = resolve_identifiers(team_id, bundle_id, app_name)
    return {
        "WFWorkflowActions": [
            {
                "WFWorkflowActionIdentifier": action_id,
                "WFWorkflowActionParameters": {
                    "UUID": ACTION_UUID,
                    "AppIntentDescriptor": {
                        "AppIntentIdentifier": INTENT_ID,
                        "BundleIdentifier": resolved_bundle,
                        "Name": resolved_app,
                        "TeamIdentifier": resolved_team,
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


def verify_shortcut(path: Path, team_id: str | None = None, bundle_id: str | None = None, app_name: str | None = None) -> None:
    resolved_team, resolved_bundle, resolved_app, action_id = resolve_identifiers(team_id, bundle_id, app_name)
    raw = path.read_bytes()
    assert raw.startswith(b"bplist00"), f"Expected binary plist header, got {raw[:8]!r}"
    loaded = plistlib.loads(raw)
    actions = loaded.get("WFWorkflowActions", [])
    assert len(actions) == 1, f"Expected 1 action, got {len(actions)}"
    action = actions[0]
    assert action.get("WFWorkflowActionIdentifier") == action_id
    desc = action.get("WFWorkflowActionParameters", {}).get("AppIntentDescriptor", {})
    assert desc.get("BundleIdentifier") == resolved_bundle
    assert desc.get("TeamIdentifier") == resolved_team
    assert desc.get("Name") == resolved_app
    assert desc.get("AppIntentIdentifier") == INTENT_ID


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", required=True, help="Output .shortcut path")
    parser.add_argument("--team-id", default=None, help="Apple Developer Team ID (overrides TEAM_ID/TEAMID)")
    parser.add_argument("--bundle-id", default=None, help="App bundle identifier (overrides BUNDLE_ID)")
    parser.add_argument("--app-name", default=None, help="Display app name (overrides APP_NAME)")
    parser.add_argument("--verify", action="store_true", help="Re-read and verify written binary plist")
    args = parser.parse_args()

    out = Path(args.output)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(plistlib.dumps(build_shortcut(args.team_id, args.bundle_id, args.app_name), fmt=plistlib.FMT_BINARY))

    if args.verify:
        verify_shortcut(out, args.team_id, args.bundle_id, args.app_name)
    print(f"Wrote {out} ({out.stat().st_size} bytes)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
