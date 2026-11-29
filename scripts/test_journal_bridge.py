"""Run the real journal bridge/tests on macOS without compiling unrelated device UI.

The only shim is UIApplication's protected-data notification name. No journal,
diagnostic, lock or mutation logic is replaced. Full iOS app checks remain required.
"""
from pathlib import Path
import os
import subprocess
import tempfile

repo = Path(__file__).resolve().parents[1]
root = Path(tempfile.mkdtemp(prefix='trio-journal-', dir=os.environ.get('RUNNER_TEMP')))
(root / 'Sources/JournalProbe').mkdir(parents=True)
(root / 'Tests/JournalProbeTests').mkdir(parents=True)
(root / 'Package.swift').write_text('''// swift-tools-version: 5.9
import PackageDescription
let package = Package(name: "JournalProbe", platforms: [.macOS(.v14)],
    dependencies: [.package(path: "''' + (repo / 'PrivacyKit').as_posix() + '''")],
    targets: [
        .target(name: "JournalProbe", dependencies: [.product(name: "PrivacyKit", package: "PrivacyKit")]),
        .testTarget(name: "JournalProbeTests", dependencies: ["JournalProbe"])
    ])
''', encoding='utf-8')
bridge = (repo / 'HiroExtensions/AlertJournalStore.swift').read_text(encoding='utf-8')
assert bridge.count('import UIKit') == 1
bridge = bridge.replace('import UIKit', 'enum UIApplication { static let protectedDataDidBecomeAvailableNotification = Notification.Name("test.protectedData") }')
(root / 'Sources/JournalProbe/AlertJournalStore.swift').write_text(bridge, encoding='utf-8')
(root / 'Sources/JournalProbe/DiagnosticEvents.swift').write_bytes((repo / 'Trio/Sources/Logger/Export/DiagnosticEvents.swift').read_bytes())
identifiers = (repo / 'Trio/Sources/Models/NotificationIdentifiers.swift').read_text(encoding='utf-8').split('enum NotificationCategoryIdentifier')[0]
(root / 'Sources/JournalProbe/NotificationIdentifiers.swift').write_text(identifiers, encoding='utf-8')
tests = (repo / 'TrioTests/Logging/DiagnosticEventTests.swift').read_text(encoding='utf-8').split('@Suite("Diagnostic Event Tests", .serialized)')[0]
assert 'struct HiroAlertJournalConcurrencyTests' in tests
tests = tests.replace('@testable import Trio', '@testable import JournalProbe')
(root / 'Tests/JournalProbeTests/JournalTests.swift').write_text(tests, encoding='utf-8')
raise SystemExit(subprocess.call(['swift', 'test', '--package-path', str(root)]))
