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
