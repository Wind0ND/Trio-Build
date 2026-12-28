"""Compile actual Ottai sources in a disposable macOS Swift package; no BLE/network."""
from pathlib import Path
import shutil, subprocess, tempfile, sys
root = Path(__file__).resolve().parents[1]
files = ["BLE/Transport/OttaiActivationSequence.swift", "BLE/Transport/OttaiGATT.swift", "BLE/Transport/OttaiGATTTransport.swift", "Sensor/OttaiActivationFrame.swift", "Sensor/OttaiSensorStore.swift", "Sensor/OttaiSensorLifecycle.swift", "Models/DeviceInfo.swift", "Models/Calibration.swift", "Crypto/AESECB.swift", "Crypto/CRC16.swift", "Common/OttaiSensorKit.swift"]
with tempfile.TemporaryDirectory(prefix="ottai-activation-") as temporary:
    package = Path(temporary)
    shutil.copy(root / "OttaiActivationTests/Package.swift", package)
    (package / "Tests").mkdir()
    for test in (root / "OttaiActivationTests/Tests").glob("*.swift"):
        if "--red" not in sys.argv or test.name == "BaselineRedTests.swift":
            shutil.copy(test, package / "Tests")
    sources = package / "Sources"
    sources.mkdir()
    for source in files:
        shutil.copy(root / "OttaiKit/OttaiKit" / source, sources)
    shutil.copy(root / "OttaiActivationTests/Support.swift", sources)
    raise SystemExit(subprocess.call(["swift", "test", "--package-path", str(package)]))
