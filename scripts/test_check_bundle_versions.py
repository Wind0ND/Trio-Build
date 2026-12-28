import io
import plistlib
import unittest
import zipfile

from check_bundle_versions import check


INFO = plistlib.dumps({'CFBundleShortVersionString': '1.0.2', 'CFBundleVersion': '47'})
APP = 'Payload/hiro.app'
FRAMEWORK = APP + '/Frameworks/Device.framework'
EXTENSION = APP + '/Watch/Watch.app/PlugIns/Display.appex'


def ipa(entries):
    buffer = io.BytesIO()
    with zipfile.ZipFile(buffer, 'w') as archive:
        for path, data in entries.items():
            archive.writestr(path, data)
    return buffer


class BundleVersionTests(unittest.TestCase):
    def test_nested_bundles_without_zip_directory_entries(self):
        bundles = [APP, FRAMEWORK, APP + '/Watch/Watch.app', EXTENSION]
        entries = {bundle + '/Info.plist': INFO for bundle in bundles}
        self.assertEqual(check(ipa(entries)), 4)

    def test_embedded_framework_missing_entire_plist(self):
        archive = ipa({APP + '/Info.plist': INFO, FRAMEWORK + '/Device': b'code'})
        with self.assertRaisesRegex(ValueError, 'Device.framework/Info.plist'):
            check(archive)

    def test_main_app_missing_plist_despite_valid_framework(self):
        archive = ipa({APP + '/hiro': b'code', FRAMEWORK + '/Info.plist': INFO})
        with self.assertRaisesRegex(ValueError, 'hiro.app/Info.plist'):
            check(archive)

    def test_bundle_outside_payload_cannot_stand_in_for_app(self):
        with self.assertRaisesRegex(ValueError, 'Payload'):
            check(ipa({'Archive/Other.app/Info.plist': INFO}))

    def test_plist_still_requires_both_version_keys(self):
        archive = ipa({APP + '/Info.plist': plistlib.dumps({'CFBundleVersion': '47'})})
        with self.assertRaisesRegex(ValueError, 'CFBundleShortVersionString'):
            check(archive)


if __name__ == '__main__':
    unittest.main()
