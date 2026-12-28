"""Validate port packaging, not glucose behavior or hardware compatibility."""
from pathlib import Path
import hashlib
import json
import xml.etree.ElementTree as ET

root = Path(__file__).resolve().parents[1]
provenance = json.loads((root / "upstream-provenance.json").read_text(encoding="utf-8"))
for relative, expected in provenance["unmodified_files"].items():
    assert hashlib.sha256((root / relative).read_bytes()).hexdigest() == expected, relative
for path in root.rglob("*.xcscheme"):
    ET.parse(path)
for path in root.rglob("contents.xcworkspacedata"):
    ET.parse(path)
project = (root / "HiroSibionicsKit.xcodeproj/project.pbxproj").read_text(encoding="utf-8")
source_roots = ["HiroSibionicsKit", "HiroSibionicsKitUI", "HiroSibionicsKitTests", "HiroSibionicsKitPlugin", "SibionicsCore/Sources/SibionicsCore"]
files = [path for directory in source_roots for path in (root / directory).rglob("*.swift")]
for path in files:
    assert f"{path.name} in Sources" in project, path
    assert "import SibionicsKit" not in path.read_text(encoding="utf-8"), path
for product in ["HiroSibionicsKit.framework", "HiroSibionicsKitUI.framework", "HiroSibionicsKitPlugin.loopplugin"]:
    assert product in project, product
print(f"PASS: {len(files)} Swift files referenced; XML/products/module imports valid; {len(provenance['unmodified_files'])} pinned files intact")

# Audit the explicit standalone test boundary. Manager/UI/history integration
# files stay in the Xcode suite; the protocol suite must have no LoopKit import
# or manager/HealthKit data types. This supplements, not replaces, Swift compile.
import re
package = (root / "Package.swift").read_text(encoding="utf-8")
session_test_target = package.split('.testTarget(name: "SibionicsSessionTests"', 1)[1]
selected_sources = session_test_target.split('sources: [', 1)[1].split(']', 1)[0]
selected = re.findall(r'"([^"]+\.swift)"', selected_sources)
assert selected == ["SibionicsConnectionSessionTests.swift"], selected
standalone_tests = list((root / "SibionicsCore/Tests/SibionicsCoreTests").rglob("*.swift"))
standalone_tests += [root / "HiroSibionicsKitTests" / relative for relative in selected]
for path in standalone_tests:
    source = path.read_text(encoding="utf-8")
    assert not re.search(r'^\s*(?:@testable\s+)?import\s+(?:LoopKit|LoopKitUI|UIKit|HealthKit)\b', source, re.M), path
    assert not re.search(r'\b(?:CGMManager|CGMManagerDelegate|CGMManagerStatusObserver|NewGlucoseSample|PersistedCgmEvent)\b', source), path
print(f"PASS: standalone boundary audited: {len(standalone_tests)} core/session test files; no LoopKit/UIKit/HealthKit imports or manager data types")
