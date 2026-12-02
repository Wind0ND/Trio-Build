"""Check actual embedded executable bundles before an IPA is uploaded."""
import plistlib
import re
import sys
import zipfile


def check(ipa):
    failures = []
    bundles = set()
    with zipfile.ZipFile(ipa) as package:
        entries = set(package.namelist())
        for name in entries:
            parts = name.split('/')
            if len(parts) < 3 or parts[0] != 'Payload' or not parts[1].endswith('.app'):
                continue
            # ZIP files need not have directory entries. A binary or resource
            # still identifies its containing bundle if Info.plist is missing.
            for index, part in enumerate(parts[:-1]):
                if part.endswith(('.app', '.appex', '.framework')):
                    bundles.add('/'.join(parts[:index + 1]))
        if not bundles:
            raise ValueError('No app bundle found in Payload')
        for bundle in sorted(bundles):
            name = bundle + '/Info.plist'
            if name not in entries:
                failures.append(f'{name}: missing')
                continue
            info = plistlib.loads(package.read(name))
            for key in ('CFBundleShortVersionString', 'CFBundleVersion'):
                value = info.get(key)
                if not isinstance(value, str) or not re.fullmatch(r'\d+(?:\.\d+){0,2}', value):
                    failures.append(f'{name}: missing/invalid {key}')
    if failures:
        raise ValueError('\n'.join(failures))
    count = len(bundles)
    print(f'Bundle version validation passed: {count} executable bundles')
    return count


if __name__ == '__main__':
    check(sys.argv[1])
