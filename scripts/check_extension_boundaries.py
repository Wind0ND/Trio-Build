"""Check extension routes, independent owners, Xcode integrity, and Phase 1 architectural guardrails."""
from pathlib import Path
import json
import re
import subprocess
import sys

root = Path(__file__).resolve().parents[1]


def parse_pbxproj(path: Path) -> dict:
    if sys.platform == "darwin":
        return json.loads(subprocess.check_output(["plutil", "-convert", "json", "-o", "-", str(path)]))["objects"]
    from openstep_parser import OpenStepDecoder
    return OpenStepDecoder.ParseFromString(path.read_text(encoding="utf-8"))["objects"]


def validate_pbxproj(path: Path, objects: dict) -> None:
    project = next(v for v in objects.values() if v.get("isa") == "PBXProject")
    for ref in project.get("packageReferences", []):
        assert ref in objects, f"{path}: dangling packageReference {ref}"
    for obj_id, obj in objects.items():
        isa = obj.get("isa")
        if isa == "PBXBuildFile":
            for key in ("fileRef", "productRef"):
                if key in obj:
                    assert obj[key] in objects, f"{path}: dangling {key} {obj[key]} in {obj_id}"
        elif isa == "XCSwiftPackageProductDependency":
            if "package" in obj:
                assert obj["package"] in objects, f"{path}: dangling package {obj['package']} in {obj_id}"
        elif isa == "PBXNativeTarget":
            for phase in obj.get("buildPhases", []):
                assert phase in objects, f"{path}: dangling buildPhase {phase} in {obj_id}"
            for dep in obj.get("packageProductDependencies", []):
                assert dep in objects, f"{path}: dangling packageProductDependency {dep} in {obj_id}"
        elif isa == "PBXFrameworksBuildPhase":
            for build_file in obj.get("files", []):
                assert build_file in objects, f"{path}: dangling framework buildFile {build_file} in {obj_id}"


trio_pbx = root / "Trio.xcodeproj/project.pbxproj"
objects = parse_pbxproj(trio_pbx)
validate_pbxproj(trio_pbx, objects)

medtrum_pbx = root / "MedtrumKit/MedtrumKit.xcodeproj/project.pbxproj"
validate_pbxproj(medtrum_pbx, parse_pbxproj(medtrum_pbx))


def explicit_sources(target_name: str) -> list[str]:
    target, = [value for value in objects.values() if value.get("isa") == "PBXNativeTarget" and value.get("name") == target_name]
    return [objects[objects[build]["fileRef"]]["path"]
            for phase_id in target["buildPhases"]
            if objects[phase_id]["isa"] == "PBXSourcesBuildPhase"
            for build in objects[phase_id].get("files", [])]


# Dynamically verify all Swift files in HiroExtensions/ are compiled exactly once in Trio target.
sources = explicit_sources("Trio")
extension_files = sorted(p.name for p in (root / "HiroExtensions").glob("*.swift"))
assert extension_files, "HiroExtensions must contain Swift files"
for name in extension_files:
    assert sources.count(name) == 1, (name, "must be compiled once by the App")

assert explicit_sources("Trio Watch App").count("LowGlucoseAlarmPolicy.swift") == 1
assert len([o for o in objects.values() if o.get("isa") == "PBXFileSystemSynchronizedRootGroup"]) > 0

# Architectural guardrails: legacy dead packages & banned patterns must stay removed.
for retired in ("SiBionicsKit", "HiroLoggingKit"):
    assert not (root / retired).exists(), f"{retired} must remain removed"
    assert retired not in trio_pbx.read_text(encoding="utf-8"), f"{retired} reference remains in project.pbxproj"

for retired_journal in (
    "PrivacyKit/Sources/PrivacyKit/AlertJournal.swift",
    "PrivacyKit/Sources/PrivacyKit/AlertJournalRepository.swift",
):
    assert not (root / retired_journal).exists(), f"{retired_journal} must remain removed"

for alert_dir in ("HiroCore", "HiroExtensions", "Trio/Sources/Services/Alerts"):
    for swift_file in (root / alert_dir).rglob("*.swift"):
        assert "NSRecursiveLock" not in swift_file.read_text(encoding="utf-8"), (
            f"{swift_file.relative_to(root)} must use NSLock instead of NSRecursiveLock"
        )

assert "Timer.scheduledTimer" not in (root / "HiroExtensions/BasalPulseAlarms.swift").read_text(encoding="utf-8"), (
    "BasalPulseAlarms.swift must remain event-driven without Timer.scheduledTimer polling"
)
for loop_file in (
    "HiroExtensions/LoopTimeoutReminderPreferences.swift",
    "Trio/Sources/Services/Alerts/NotLoopingMonitor.swift",
):
    text = (root / loop_file).read_text(encoding="utf-8")
    assert "RepeatPlan" not in text and "restoreLegacyRepeat" not in text, (
        f"{loop_file} must not reintroduce legacy Build 56 RepeatPlan shims"
    )
assert "hiro.mealRise" not in (root / "Trio/Sources/Services/Alerts/TrioAlertManager.swift").read_text(encoding="utf-8")

for medtrum_dir in ("MedtrumKit", "MedtrumLifecycleKit"):
    for swift_file in (root / medtrum_dir).rglob("*.swift"):
        assert "ProcessInfo.processInfo.systemUptime" not in swift_file.read_text(encoding="utf-8"), (
            f"{swift_file.relative_to(root)} must use HiroClock.bootTime() instead of systemUptime"
        )

ottai_client = (root / "OttaiKit/OttaiKit/Server/Crypto/OttaiEnvelopedClient.swift").read_text(encoding="utf-8")
assert "wireLoggingEnabled || backend.isOttaiCn" not in ottai_client, "CN production must not force plaintext wire logging"

# Phase 3A architectural guardrails: host seams, keep-alive clock/host protocol, CommonCrypto PBKDF2.
for decoupled_file in (
    "Trio/Sources/APS/APSManager.swift",
    "Trio/Sources/Modules/Home/View/HomeRootView.swift",
    "HiroExtensions/BasalOnlyDosingMode.swift",
    "HiroExtensions/PumpDeliveryConfirmation.swift",
):
    text = (root / decoupled_file).read_text(encoding="utf-8")
    assert "MedtrumPumpManager" not in text and "import MedtrumKit" not in text, (
        f"{decoupled_file} must use HiroPumpCapabilities seam instead of concrete MedtrumKit dependency"
    )

fetch_glucose = (root / "Trio/Sources/APS/FetchGlucoseManager.swift").read_text(encoding="utf-8")
assert "HiroAiDEXCGMManager" not in fetch_glucose and 'contains("Libre")' not in fetch_glucose, (
    "FetchGlucoseManager.swift must use HiroCGMCapabilities seam"
)

keep_alive_source = (root / "BackgroundKeepAliveKit/Sources/BackgroundKeepAliveKit/BackgroundKeepAlive.swift").read_text(encoding="utf-8")
assert "ProcessInfo.processInfo.systemUptime" not in keep_alive_source, (
    "BackgroundKeepAlive.swift must use KeepAliveClock.continuousSeconds()"
)
for banned_keep_alive in ("ReminderDeliveryArchive", "limited", "stallMinutes", "maxSessionMinutes"):
    assert banned_keep_alive not in keep_alive_source, (
        f"BackgroundKeepAlive.swift must not retain retired symbol {banned_keep_alive}"
    )

privacy_cred = (root / "PrivacyKit/Sources/PrivacyAppKit/PrivacyCredential.swift").read_text(encoding="utf-8")
assert "CCKeyDerivationPBKDF" in privacy_cred, "PrivacyCredential.swift must use CommonCrypto CCKeyDerivationPBKDF"

# Phase 3B architectural guardrails: AiDEX polling/drift/lifetime & Medtrum structured basal recovery.
aidex_conn = (root / "AiDEXKit/Sources/AiDEXKit/AiDEXNativeConnection.swift").read_text(encoding="utf-8")
assert "45_000_000_000" not in aidex_conn and "pollTask" not in aidex_conn, (
    "AiDEXNativeConnection.swift must remain event-driven without 45s pollTask loop"
)
medtrum_recovery = (root / "MedtrumKit/MedtrumKit/PumpManager/MedtrumBasalRecovery.swift").read_text(encoding="utf-8")
for banned_medtrum in ("legacyBasalPredecessor", "MedtrumBasalRecoveryLogEntry", "parseStateUpdate("):
    assert banned_medtrum not in medtrum_recovery, (
        f"MedtrumBasalRecovery.swift must not reintroduce {banned_medtrum}"
    )
ddm = (root / "Trio/Sources/APS/DeviceDataManager.swift").read_text(encoding="utf-8")
assert "legacyBasalEvidenceProvider" not in ddm, "DeviceDataManager.swift must not wire legacyBasalEvidenceProvider"

# Phase 4 architectural guardrails: HomeRootView GeometryReader budget, HomeStateModel CGM decoupling & AlarmControlsSettingsView resolver decoupling.
home_root_view = (root / "Trio/Sources/Modules/Home/View/HomeRootView.swift").read_text(encoding="utf-8")
assert home_root_view.count("GeometryReader") <= 2, (
    f"HomeRootView.swift must use at most 2 GeometryReaders (found {home_root_view.count('GeometryReader')})"
)
assert "is24HourFormat" not in home_root_view and "formatTimeRange(" not in home_root_view, (
    "HomeRootView.swift must not retain dead time formatting helpers"
)

home_state_model = (root / "Trio/Sources/Modules/Home/HomeStateModel.swift").read_text(encoding="utf-8")
for cgm_module in (
    "AccuChekKit", "EversenseKit", "G6SensorKit", "G7SensorKit",
    "LibreLoop", "LibreTransmitter", "OttaiKit", "HiroSibionicsKit", "SyaiKit",
):
    assert f"import {cgm_module}" not in home_state_model, (
        f"HomeStateModel.swift must not import concrete CGM module {cgm_module}"
    )

alarm_controls = (root / "HiroExtensions/AlarmControlsSettingsView.swift").read_text(encoding="utf-8")
assert "TrioApp.resolver" not in alarm_controls, (
    "AlarmControlsSettingsView.swift must inject dependencies instead of reading TrioApp.resolver"
)

# Build 66 / Build 77 LiveActivity / Dynamic Island guardrails.
waveform_view = (root / "PrivacyKit/Sources/PrivacyKit/PrivacyWaveformView.swift").read_text(encoding="utf-8")
assert ": Layout" not in waveform_view, (
    "PrivacyWaveformView.swift must not use custom SwiftUI Layout protocol inside WidgetKit extensions"
)
assert "Canvas(" not in waveform_view and "Canvas {" not in waveform_view, (
    "PrivacyWaveformView.swift must not use SwiftUI Canvas inside WidgetKit extensions (offscreen rasterization black-capsule risk)"
)
app_info_plist = (root / "Trio/Resources/Info.plist").read_text(encoding="utf-8")
assert "NSSupportsLiveActivitiesFrequentUpdates" in app_info_plist, (
    "Info.plist must declare NSSupportsLiveActivitiesFrequentUpdates"
)
live_activity_view = (root / "LiveActivity/Views/LiveActivityView.swift").read_text(encoding="utf-8")
assert "UIScreen.main" not in live_activity_view, (
    "LiveActivityView.swift must not reference UIScreen.main inside WidgetKit extension"
)

try:
    import yaml
    for wf in (root / ".github/workflows").glob("*.yml"):
        yaml.safe_load(wf.read_text(encoding="utf-8"))
except ImportError:
    pass

catalog = (root / "HiroExtensions/FeatureCatalog.swift").read_text(encoding="utf-8")
routes = re.findall(r'view: \.(\w+)', catalog)
screen = (root / "Trio/Sources/Router/Screen.swift").read_text(encoding="utf-8")
for route in set(routes):
    assert re.search(r'case ' + route + r'\b', screen), route
    assert re.search(r'case \.' + route + r':', screen), route
assert "HiroExtensionCatalog.navigationItems" in (root / "HiroExtensions/ExtensionsSettingsView.swift").read_text(encoding="utf-8")
assert "static let extensionItems = HiroExtensionCatalog.searchItems" in (root / "Trio/Sources/Modules/Settings/SettingItems.swift").read_text(encoding="utf-8")

owners = ["HiroExtensions", "HiroBranding", "HiroCore", "PrivacyKit", "BackgroundKeepAliveKit",
          "MedtrumLifecycleKit", "MedtrumKit", "CGMSetupKit", "OttaiKit", "AiDEXKit", "HiroSibionicsKit"]
register = (root / "HiroExtensions/FEATURES.md").read_text(encoding="utf-8")
for owner in owners:
    assert (root / owner).is_dir(), owner
    assert owner in register, (owner, "missing maintenance owner")
print(f"Extension boundary check passed: {len(owners)} owners, {len(extension_files)} HiroExtensions files, {len(set(routes))} routes; pbxproj & guardrails verified.")
