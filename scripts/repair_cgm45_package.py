"""Repair only two version plists in the rejected, already tested build45 IPA."""
import hashlib
import json
from pathlib import Path
import plistlib
import shutil
import subprocess
import sys
import tempfile

from check_bundle_versions import check

COMPILED_SOURCE = '9e0c2742e791326de1b1792b15c1178176278d4a'
ORIGINAL_IPA_SHA256 = '7305729adac25c1882a64a63e0618d9d97bcf9653579967897f2c5d7964bb4ff'
FRAMEWORKS = ['HiroSibionicsKit', 'HiroSibionicsKitUI']


def run(args, cwd=None):
    try:
        return subprocess.run(args, cwd=cwd, check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE).stdout
    except subprocess.CalledProcessError as error:
        sys.stderr.write(error.stderr.decode(errors='replace')[:4000])
        raise


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def entitlements(bundle):
    value = run(['codesign', '-d', '--entitlements', ':-', str(bundle)])
    return plistlib.loads(value) if value.strip() else {}


def unsigned_digest(binary, scratch, name):
    copy = scratch / name
    shutil.copy2(binary, copy)
    run(['codesign', '--remove-signature', str(copy)])
    return digest(copy)


def main(original, output):
    assert sys.platform == 'darwin', 'Signing requires macOS'
    assert digest(original) == ORIGINAL_IPA_SHA256, 'Unexpected input IPA'
    packaging_source = run(['git', 'rev-parse', 'HEAD']).decode().strip()
    permitted = {'HiroSibionicsKit/project.yml', 'HiroSibionicsKit/HiroSibionicsKit.xcodeproj/project.pbxproj',
                 'fastlane/Fastfile', '.github/workflows/repair_cgm45.yml',
                 'scripts/check_bundle_versions.py', 'scripts/repair_cgm45_package.py'}
    changed = set(run(['git', 'diff', '--name-only', COMPILED_SOURCE, packaging_source]).decode().splitlines())
    assert changed and changed <= permitted, 'Compiled source changed outside packaging fix'
    project = 'HiroSibionicsKit/HiroSibionicsKit.xcodeproj/project.pbxproj'
    old = run(['git', 'show', COMPILED_SOURCE + ':' + project]).decode()
    expected = old
    for name in FRAMEWORKS + ['HiroSibionicsKitPlugin']:
        marker = '\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = org.loopkit.' + name + ';'
        assert expected.count(marker) == 2
        expected = expected.replace(marker, '\t\t\t\tMARKETING_VERSION = 1.0.2;\n' + marker)
    assert Path(project).read_text() == expected
    with tempfile.TemporaryDirectory(prefix='hiro45-package-') as temporary:
        scratch = Path(temporary)
        payload_root = scratch / 'package'
        run(['ditto', '-x', '-k', str(original), str(payload_root)])
        app, = (payload_root / 'Payload').glob('*.app')
        info = plistlib.loads((app / 'Info.plist').read_bytes())
        assert info['CFBundleVersion'] == '45' and info['CFBundleShortVersionString'] == '1.0.2'
        details = plistlib.loads((app / 'BuildDetails.plist').read_bytes())
        assert details['com-trio-commit-sha'] and COMPILED_SOURCE.startswith(details['com-trio-commit-sha'])
        run(['codesign', '--verify', '--deep', '--strict', str(app)])
        certificate_prefix = scratch / 'original-cert'
        run(['codesign', '-d', '--extract-certificates=' + str(certificate_prefix), str(app)])
        identity = hashlib.sha1(Path(str(certificate_prefix) + '0').read_bytes()).hexdigest().upper()
        identities = run(['security', 'find-identity', '-v', '-p', 'codesigning']).decode()
        assert identity in identities, 'Original signing identity is not installed; no certificate substitution'
        bundles = [app / 'Frameworks' / (name + '.framework') for name in FRAMEWORKS] + [app]
        originals = {p.relative_to(payload_root).as_posix(): digest(p) for p in payload_root.rglob('*') if p.is_file()}
        before_entitlements = {b.name: entitlements(b) for b in bundles}
        binaries = {b: b / plistlib.loads((b / 'Info.plist').read_bytes())['CFBundleExecutable'] for b in bundles}
        before_code = {b.name: unsigned_digest(binary, scratch, 'before-' + b.name + '.macho') for b, binary in binaries.items()}
        changed_plists = []
        for name in FRAMEWORKS:
            path = app / 'Frameworks' / (name + '.framework') / 'Info.plist'
            values = plistlib.loads(path.read_bytes())
            assert values.get('CFBundleShortVersionString') is None and values['CFBundleVersion'] == '1'
            values['CFBundleShortVersionString'] = '1.0.2'
            path.write_bytes(plistlib.dumps(values, fmt=plistlib.FMT_BINARY, sort_keys=False))
            changed_plists.append(path.relative_to(payload_root).as_posix())
        for bundle in bundles:  # Sign changed frameworks before their containing application.
            run(['codesign', '--force', '--sign', identity,
                 '--preserve-metadata=identifier,entitlements,requirements,flags', '--generate-entitlement-der', str(bundle)])
        run(['codesign', '--verify', '--deep', '--strict', str(app)])
        after_code = {b.name: unsigned_digest(binary, scratch, 'after-' + b.name + '.macho') for b, binary in binaries.items()}
        assert before_code == after_code, 'Executable bytes changed beyond code signatures'
        assert before_entitlements == {b.name: entitlements(b) for b in bundles}, 'Entitlements changed'
        after = {p.relative_to(payload_root).as_posix(): digest(p) for p in payload_root.rglob('*') if p.is_file()}
        assert originals.keys() == after.keys(), 'Package file inventory changed'
        changed_files = {name for name in originals if originals[name] != after[name]}
        permitted_files = set(changed_plists)
        for bundle, binary in binaries.items():
            permitted_files.add(binary.relative_to(payload_root).as_posix())
            permitted_files.add((bundle / '_CodeSignature/CodeResources').relative_to(payload_root).as_posix())
        assert changed_files <= permitted_files, 'Unexpected package content modification'
        output.parent.mkdir(parents=True, exist_ok=True)
        assert not output.exists(), 'Output already exists'
        run(['/usr/bin/zip', '-qry', str(output), '.'], cwd=payload_root)
        count = check(output)
        proof = dict(compiledSource=COMPILED_SOURCE, packagingSource=packaging_source,
                     originalIPASHA256=ORIGINAL_IPA_SHA256, repairedIPASHA256=digest(output),
                     changedFiles=sorted(changed_files), executableHashesWithoutSignatures=after_code,
                     entitlementsUnchanged=True, originalIdentityRetained=True, strictDeepSignatureVerified=True,
                     executableBundleCount=count, build='45')
        Path('repair-verification.json').write_text(json.dumps(proof, indent=2))
        print('Repaired two framework version plists; executable content and entitlements unchanged; signatures verified')


if __name__ == '__main__':
    main(Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve())
