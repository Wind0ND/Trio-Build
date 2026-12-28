"""Narrow only the existing test target's synchronized membership in CI."""
import argparse
import json
from pathlib import Path
import re

TEST_EXCEPTIONS = '3E1D5E0630B38478009336E6'
FILES = ['DeviceCatalogTests.swift', 'AiDEXCGMIntegrationTests.swift', 'OttaiKitTests.swift']
HIRO_FILES = ['GlucoseAlertCoordinatorTests.swift', 'TrioAlertCategoryTests.swift',
              'OpenAPSSwiftTests/BasalOnlyDosingModeTests.swift', 'Logging/LogExportTests.swift',
              'HiroMealReminderSchedulingTests.swift', 'HiroMealReminderPrivacyTests.swift',
              'NotLoopingMonitorTests.swift', 'HiroDeliveryConfirmationTests.swift',
              'HiroTelemetryRecoveryTests.swift', 'TelemetrySendGateTests.swift', 'HiroRapidGlucoseTests.swift', 'HiroAlarmControlsTests.swift']


def prepare(project, include_alerts=False):
    repo = Path(__file__).resolve().parents[1]
    test_root = repo / 'TrioTests'
    selected = FILES + (HIRO_FILES if include_alerts else [])
    assert all((test_root / name).is_file() for name in selected)
    if include_alerts:
        # Catch renamed or excluded release checks before spending a build on them.
        workflow = (repo / '.github/workflows/build_trio.yml').read_text(encoding='utf-8')
        required = re.findall(r"grep -F '([^']+)' .*xcodebuild\.log", workflow)
        tests = '\n'.join((test_root / name).read_text(encoding='utf-8') for name in selected)
        missing = [title for title in required if title not in tests]
        if missing:
            raise SystemExit(f"Release checks missing from focused tests: {missing}")
    excluded = {p.relative_to(test_root).as_posix() for p in test_root.rglob('*') if p.is_file()} - set(selected)
    # Xcode treats this explicit folder as one copied resource, not individual files.
    excluded.add('OpenAPSSwiftTests/Parity/goldens')
    assert 'Info.plist' in excluded and 'QuickPickTreatmentsTests.swift' in excluded
    text = project.read_text(encoding='utf-8')
    pattern = r'(?ms)^\t\t"' + TEST_EXCEPTIONS + r'" = \{\n.*?^\t\t\};'
    found = re.search(pattern, text)
    assert found, 'Missing existing test-only membership exception object'
    old = found.group()
    assert '"target" = "38FCF3EC25E9028E0078B0D1"' in old
    replacement = '\t\t\t"membershipExceptions" = (\n' + ''.join(
        '\t\t\t\t' + json.dumps(name) + ',\n' for name in sorted(excluded)) + '\t\t\t);'
    new, count = re.subn(r'(?ms)\t\t\t"membershipExceptions" = \(.*?\n\t\t\t\);', replacement, old)
    assert count == 1
    # Keep the synchronized root and its original Info.plist exclusion together;
    # detaching the root reverses how Xcode interprets its exception membership.
    text = text[:found.start()] + new + text[found.end():]
    project.write_bytes(text.encode('utf-8'))
    print('Focused test membership:', ', '.join(selected))
    print('Excluded test-only sources/resources:', len(excluded))


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--project', type=Path, default=Path('Trio.xcodeproj/project.pbxproj'))
    parser.add_argument('--include-alerts', action='store_true')
    options = parser.parse_args()
    prepare(options.project, options.include_alerts)
