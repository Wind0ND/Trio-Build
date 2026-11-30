#!/usr/bin/env python3
"""Give the Loop plugin target a `.loopplugin` product reference.

XcodeGen derives a target's product file reference from the product type, so
the `HiroSibionicsKitPlugin` target is referenced as `HiroSibionicsKitPlugin.framework`
even though `WRAPPER_EXTENSION = loopplugin` makes the build emit
`HiroSibionicsKitPlugin.loopplugin`. Every sibling Loop plugin project references
the `.loopplugin` wrapper, and a host that embeds the plugin uses that
reference: a `.framework` path would point at a file the build never creates.

Run after `xcodegen generate` (see `Scripts/generate-project.sh`). The script is
idempotent: a project that already carries the wrapper reference is left alone.
It fails loudly when neither the stale nor the fixed reference is present, so
an XcodeGen change cannot make it quietly stop working.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

TARGET_NAME = "HiroSibionicsKitPlugin"
STALE = f"{TARGET_NAME}.framework"
FIXED = f"{TARGET_NAME}.loopplugin"

REPO_ROOT = Path(__file__).resolve().parent.parent
DEFAULT_PROJECT = REPO_ROOT / "HiroSibionicsKit.xcodeproj" / "project.pbxproj"
SCHEMES_DIR = REPO_ROOT / "HiroSibionicsKit.xcodeproj" / "xcshareddata" / "xcschemes"

NATIVE_TARGET = re.compile(
    r"\t\t([0-9A-F]{24}) /\* "
    + re.escape(TARGET_NAME)
    + r" \*/ = \{\n\t\t\tisa = PBXNativeTarget;(.*?)\n\t\t\};",
    re.S,
)
PRODUCT_REFERENCE = re.compile(r"productReference = ([0-9A-F]{24}) /\* ")


def fail(message: str) -> None:
    print(f"fix-plugin-product-ref: error: {message}", file=sys.stderr)
    raise SystemExit(1)


def product_reference_id(project: str) -> str:
    target = NATIVE_TARGET.search(project)
    if target is None:
        fail(f"no PBXNativeTarget named {TARGET_NAME} in the project")
    reference = PRODUCT_REFERENCE.search(target.group(2))
    if reference is None:
        fail(f"{TARGET_NAME} has no productReference")
    return reference.group(1)


def main() -> None:
    path = Path(sys.argv[1]) if len(sys.argv) > 1 else DEFAULT_PROJECT
    try:
        project = path.read_text(encoding="utf-8")
    except FileNotFoundError:
        fail(f"no project at {path}; run xcodegen generate first")

    reference_id = product_reference_id(project)

    if STALE not in project:
        if FIXED not in project:
            fail(
                f"{TARGET_NAME} is referenced as neither {STALE} nor {FIXED}; "
                "update this script for the new XcodeGen output"
            )
        print(f"fix-plugin-product-ref: {path} already references {FIXED}")
    else:
        file_reference = re.compile(
            r"(\t\t"
            + reference_id
            + r" /\* [^*]+ \*/ = \{isa = PBXFileReference;[^\n]*path = )"
            + re.escape(STALE)
            + ";"
        )
        if file_reference.search(project) is None:
            fail(
                f"no PBXFileReference {reference_id} with path = {STALE}; "
                "update this script for the new XcodeGen output"
            )
        project = file_reference.sub(r"\1" + FIXED + ";", project)
        project = project.replace(STALE, FIXED)
        path.write_text(project, encoding="utf-8")
        print(f"fix-plugin-product-ref: rewrote {STALE} to {FIXED} in {path}")

    if STALE in project:
        fail(f"{STALE} still present in {path} after rewriting")

    for scheme in sorted(SCHEMES_DIR.glob("*.xcscheme")):
        content = scheme.read_text(encoding="utf-8")
        if STALE not in content:
            continue
        scheme.write_text(content.replace(STALE, FIXED), encoding="utf-8")
        print(f"fix-plugin-product-ref: rewrote {STALE} to {FIXED} in {scheme}")


if __name__ == "__main__":
    main()
