#!/usr/bin/env python3
"""Enable Android core-library desugaring for generated Flutter app projects."""
from __future__ import annotations

import re
import sys
from pathlib import Path

DESUGAR_COORDINATE = "com.android.tools:desugar_jdk_libs:2.1.4"


def _insert_into_block(source: str, block_name: str, statement: str) -> str:
    pattern = re.compile(r"(?m)^([ \t]*)" + re.escape(block_name) + r"\s*\{\s*$")
    matches = list(pattern.finditer(source))
    if len(matches) != 1:
        raise ValueError(f"Expected exactly one {block_name} block, found {len(matches)}")
    match = matches[0]
    indent = match.group(1) + "    "
    insertion = "\n" + indent + statement
    return source[: match.end()] + insertion + source[match.end() :]


def transform_gradle(source: str, *, kotlin_dsl: bool) -> str:
    """Return Gradle source with desugaring enabled; safe to call repeatedly."""
    flag = (
        "isCoreLibraryDesugaringEnabled = true"
        if kotlin_dsl
        else "coreLibraryDesugaringEnabled true"
    )
    dependency = (
        f'coreLibraryDesugaring("{DESUGAR_COORDINATE}")'
        if kotlin_dsl
        else f"coreLibraryDesugaring '{DESUGAR_COORDINATE}'"
    )

    if flag not in source:
        source = _insert_into_block(source, "compileOptions", flag)

    if DESUGAR_COORDINATE not in source:
        dependency_pattern = re.compile(r"(?m)^([ \t]*)dependencies\s*\{\s*$")
        matches = list(dependency_pattern.finditer(source))
        if len(matches) > 1:
            raise ValueError("Expected at most one dependencies block")
        if matches:
            match = matches[0]
            indent = match.group(1) + "    "
            source = source[: match.end()] + "\n" + indent + dependency + source[match.end() :]
        else:
            source = source.rstrip() + "\n\ndependencies {\n    " + dependency + "\n}\n"

    return source if source.endswith("\n") else source + "\n"


def configure_android_app(app_dir: Path) -> Path:
    candidates = [app_dir / "build.gradle.kts", app_dir / "build.gradle"]
    gradle_file = next((candidate for candidate in candidates if candidate.is_file()), None)
    if gradle_file is None:
        raise FileNotFoundError(
            f"No build.gradle.kts or build.gradle found in {app_dir}"
        )
    original = gradle_file.read_text(encoding="utf-8")
    updated = transform_gradle(original, kotlin_dsl=gradle_file.suffix == ".kts")
    if updated != original:
        gradle_file.write_text(updated, encoding="utf-8")
    print(f"Core library desugaring enabled in {gradle_file}")
    return gradle_file


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("Usage: enable_android_desugaring.py <android-app-directory>")
    try:
        configure_android_app(Path(sys.argv[1]))
    except (FileNotFoundError, ValueError) as error:
        print(f"::error::{error}")
        raise SystemExit(1) from error
