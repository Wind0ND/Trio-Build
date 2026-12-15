"""Check extension routes, independent owners and actual Xcode source membership."""
from pathlib import Path
import json
import re
import subprocess
import sys

root = Path(__file__).resolve().parents[1]
project = root / "Trio.xcodeproj/project.pbxproj"
if sys.platform == "darwin":
    objects = json.loads(subprocess.check_output(["plutil", "-convert", "json", "-o", "-", str(project)]))["objects"]
else:
    from openstep_parser import OpenStepDecoder
    objects = OpenStepDecoder.ParseFromString(project.read_text(encoding="utf-8"))["objects"]


def explicit_sources(target_name):
    target, = [value for value in objects.values() if value.get("isa") == "PBXNativeTarget" and value.get("name") == target_name]
    return [objects[objects[build]["fileRef"]]["path"]
            for phase_id in target["buildPhases"]
            if objects[phase_id]["isa"] == "PBXSourcesBuildPhase"
            for build in objects[phase_id].get("files", [])]


sources = explicit_sources("Trio")
for name in ["FeatureCatalog.swift", "LowGlucoseAlarmPolicy.swift", "ExtensionsSettingsView.swift",
             "LogArchive.swift", "LogExportSettingsView.swift", "DeliveryConfirmationWindow.swift",
             "AttestationRecovery.swift", "PumpDeliveryConfirmation.swift", "GlucoseRatePolicy.swift", "AlarmHandoff.swift", "CompactChartPolicy.swift", "GlucoseRateAlarms.swift", "MealRisePolicy.swift", "MealRiseMonitor.swift", "MealRiseSettingsView.swift", "GlucoseRateSettingsSection.swift", "RecentAlertRow.swift", "CompactChartPresentation.swift", "SystemAlarmObservation.swift", "AlarmControlsPolicy.swift", "AlarmControlsSettingsView.swift", "AlarmControlsIntegration.swift"]:
    assert sources.count(name) == 1, (name, "must be compiled once by the App")
    assert (root / "HiroExtensions" / name).is_file()
assert explicit_sources("Trio Watch App").count("LowGlucoseAlarmPolicy.swift") == 1
assert len([o for o in objects.values() if o.get("isa") == "PBXFileSystemSynchronizedRootGroup"]) > 0

catalog = (root / "HiroExtensions/FeatureCatalog.swift").read_text(encoding="utf-8")
routes = re.findall(r'view: \.(\w+)', catalog)
screen = (root / "Trio/Sources/Router/Screen.swift").read_text(encoding="utf-8")
for route in set(routes):
    assert re.search(r'case ' + route + r'\b', screen), route
    assert re.search(r'case \.' + route + r':', screen), route
assert "HiroExtensionCatalog.navigationItems" in (root / "HiroExtensions/ExtensionsSettingsView.swift").read_text(encoding="utf-8")
assert "static let extensionItems = HiroExtensionCatalog.searchItems" in (root / "Trio/Sources/Modules/Settings/SettingItems.swift").read_text(encoding="utf-8")

owners = ["HiroExtensions", "HiroBranding", "HiroLoggingKit", "PrivacyKit", "BackgroundKeepAliveKit",
          "MedtrumLifecycleKit", "MedtrumKit", "CGMSetupKit", "OttaiKit", "AiDEXKit", "HiroSibionicsKit"]
register = (root / "HiroExtensions/FEATURES.md").read_text(encoding="utf-8")
for owner in owners:
    assert (root / owner).is_dir(), owner
    assert owner in register, (owner, "missing maintenance owner")
print(f"Extension boundary check passed: {len(owners)} owners, {len(set(routes))} routes; App/Watch members verified.")
