#!/usr/bin/env python3
"""Add Android's user-confirmed sideload install permission to a generated manifest."""
from __future__ import annotations

import sys
from pathlib import Path

PERMISSION = '<uses-permission android:name="android.permission.REQUEST_INSTALL_PACKAGES" />'


def configure(path: Path) -> None:
    if not path.is_file():
        raise FileNotFoundError(f"Android manifest not found: {path}")
    content = path.read_text(encoding="utf-8")
    if PERMISSION in content:
        return
    marker = "<application"
    index = content.find(marker)
    if index < 0:
        raise ValueError("Android manifest does not contain an application element.")
    content = content[:index] + PERMISSION + "\n    " + content[index:]
    path.write_text(content, encoding="utf-8")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: configure-apk-installer.py PATH_TO_ANDROID_MANIFEST", file=sys.stderr)
        raise SystemExit(2)
    configure(Path(sys.argv[1]))
    print("Android user-confirmed APK installation permission configured.")
