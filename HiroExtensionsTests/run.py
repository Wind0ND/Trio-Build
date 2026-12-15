"""Test the actual Foundation-only extension source without an App or device."""
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory(prefix="hiro-extension-policy-") as directory:
    package = Path(directory)
    shutil.copy(root / "HiroExtensionsTests/Package.swift", package)
    (package / "Sources").mkdir()
    shutil.copy(root / "HiroExtensions/LowGlucoseAlarmPolicy.swift", package / "Sources")
    shutil.copy(root / "HiroExtensions/DeliveryConfirmationWindow.swift", package / "Sources")
    shutil.copy(root / "HiroExtensions/AttestationRecovery.swift", package / "Sources")
    for name in ["MealRisePolicy.swift", "GlucoseRatePolicy.swift", "AlarmHandoff.swift", "CompactChartPolicy.swift", "AlarmControlsPolicy.swift"]:
        shutil.copy(root / "HiroExtensions" / name, package / "Sources")
    shutil.copytree(root / "HiroExtensionsTests/Tests", package / "Tests")
    command = ["swift", "test", "--package-path", str(package)]
    if sys.platform == "linux":
        # Corelibs Foundation can lose concurrent writes across temporary defaults suites.
        command.append("--no-parallel")
        # NSFileCoordinator is Apple-only. Keep the archive tests mandatory on macOS.
        print("Skipping LogArchiveTests on Linux (NSFileCoordinator unavailable)", flush=True)
        (package / "Tests/LogArchiveTests.swift").unlink()
    else:
        shutil.copy(root / "HiroExtensions/LogArchive.swift", package / "Sources")
    raise SystemExit(subprocess.call(command))
