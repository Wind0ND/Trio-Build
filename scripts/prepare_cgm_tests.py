"""Restrict only the CI test target's membership; never alter App targets."""
import argparse
import json
from pathlib import Path
import re

TEST_TARGET = '38FCF3EC25E9028E0078B0D1'
TEST_SOURCES = '38FCF3E925E9028E0078B0D1'
FILES = ['TrioTests/DeviceCatalogTests.swift',
         'TrioTests/AiDEXCGMIntegrationTests.swift', 'TrioTests/OttaiKitTests.swift']


def prepare(project):
    text = project.read_text(encoding='utf-8')
    repo = Path(__file__).resolve().parents[1]
    assert all((repo / name).is_file() for name in FILES)

    def change_object(identifier, update):
        nonlocal text
        pattern = r'(?ms)^\t\t"' + identifier + r'" = \{\n.*?^\t\t\};'
        found = re.search(pattern, text)
        assert found, 'Missing expected test-only project object: ' + identifier
        old = found.group()
        text = text[:found.start()] + update(old) + text[found.end():]

    def without_synced_sources(block):
        assert '"name" = "TrioTests"' in block
        pattern = r'(?ms)\t\t\t"fileSystemSynchronizedGroups" = \(.*?\n\t\t\t\);'
        block, count = re.subn(pattern, '\t\t\t"fileSystemSynchronizedGroups" = (\n\t\t\t);', block)
        assert count == 1
        return block

    change_object(TEST_TARGET, without_synced_sources)
    objects, build_files = [], []
    for index, name in enumerate(FILES):
        ref = f'C6A450{index * 2 + 1:018X}'
        build = f'C6A450{index * 2 + 2:018X}'
        assert ref not in text and build not in text
        for identifier, fields in [
            (ref, {'isa': 'PBXFileReference', 'lastKnownFileType': 'sourcecode.swift',
                   'path': name, 'sourceTree': 'SOURCE_ROOT'}),
            (build, {'isa': 'PBXBuildFile', 'fileRef': ref})
        ]:
            objects.append('\t\t' + json.dumps(identifier) + ' = {\n' +
                           ''.join('\t\t\t' + json.dumps(k) + ' = ' + json.dumps(v) + ';\n'
                                   for k, v in fields.items()) + '\t\t};\n')
        build_files.append(build)

    def selected_sources(block):
        assert '"isa" = "PBXSourcesBuildPhase"' in block
        replacement = '\t\t\t"files" = (\n' + ''.join(
            '\t\t\t\t' + json.dumps(identifier) + ',\n' for identifier in build_files) + '\t\t\t);'
        block, count = re.subn(r'(?ms)\t\t\t"files" = \(.*?\n\t\t\t\);', replacement, block)
        assert count == 1
        return block

    change_object(TEST_SOURCES, selected_sources)
    marker = '\t"objects" = {\n'
    assert text.count(marker) == 1
    text = text.replace(marker, marker + ''.join(objects), 1)
    project.write_bytes(text.encode('utf-8'))
    print('Focused CGM test membership:', ', '.join(FILES))


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--project', type=Path, default=Path('Trio.xcodeproj/project.pbxproj'))
    prepare(parser.parse_args().project)
