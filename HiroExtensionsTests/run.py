"""Test the actual Foundation-only extension source without an App or device."""
from pathlib import Path
import shutil
import subprocess
import tempfile

root = Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory(prefix="hiro-extension-policy-") as directory:
    package = Path(directory)
    shutil.copy(root / "HiroExtensionsTests/Package.swift", package)
    (package / "Sources").mkdir()
    shutil.copy(root / "HiroExtensions/LowGlucoseAlarmPolicy.swift", package / "Sources")
    shutil.copy(root / "HiroExtensions/LogArchive.swift", package / "Sources")
    shutil.copy(root / "HiroExtensions/DeliveryConfirmationWindow.swift", package / "Sources")
    shutil.copy(root / "HiroExtensions/AttestationRecovery.swift", package / "Sources")
    for name in ["GlucoseRatePolicy.swift", "AlarmHandoff.swift", "CompactChartPolicy.swift", "AlarmControlsPolicy.swift"]:
        shutil.copy(root / "HiroExtensions" / name, package / "Sources")
    shutil.copytree(root / "HiroExtensionsTests/Tests", package / "Tests")
    raise SystemExit(subprocess.call(["swift", "test", "--package-path", str(package)]))
