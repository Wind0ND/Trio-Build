"""Check actual embedded executable bundles before an IPA is uploaded."""
import plistlib
import re
import sys
import zipfile


def check(ipa):
    failures, count = [], 0
    with zipfile.ZipFile(ipa) as package:
        for name in package.namelist():
            if not name.endswith(('.app/Info.plist', '.appex/Info.plist', '.framework/Info.plist')):
                continue
            count += 1
            info = plistlib.loads(package.read(name))
            for key in ('CFBundleShortVersionString', 'CFBundleVersion'):
                value = info.get(key)
                if not isinstance(value, str) or not re.fullmatch(r'\d+(?:\.\d+){0,2}', value):
                    failures.append(f'{name}: missing/invalid {key}')
    assert count, 'No executable bundles found'
    if failures:
        raise ValueError('\n'.join(failures))
    print(f'Bundle version validation passed: {count} executable bundles')
    return count


if __name__ == '__main__':
    check(sys.argv[1])
