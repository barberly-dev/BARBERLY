#!/usr/bin/env python3
"""Configure an optional protected Android release keystore for a Flutter app."""
from __future__ import annotations

import base64
import binascii
import os
import sys
from pathlib import Path

secret_names = (
    "ANDROID_KEYSTORE_BASE64",
    "ANDROID_KEYSTORE_PASSWORD",
    "ANDROID_KEY_ALIAS",
    "ANDROID_KEY_PASSWORD",
)
values = {name: os.environ.get(name, "") for name in secret_names}
present = [bool(value) for value in values.values()]

if not any(present):
    require_signing = os.environ.get("REQUIRE_ANDROID_RELEASE_SIGNING", "").strip().lower() in {
        "1", "true", "yes"
    }
    if require_signing:
        print("::error::Stable Android release signing is required, but no signing secrets are configured.")
        sys.exit(1)
    print("::warning::No Android release keystore secrets configured. This APK uses Flutter's default debug signing and is for testing only.")
    sys.exit(0)

if not all(present):
    missing = [name for name, value in values.items() if not value]
    print("::error::Incomplete Android signing configuration. Missing secrets: " + ", ".join(missing))
    sys.exit(1)

try:
    keystore_bytes = base64.b64decode(values["ANDROID_KEYSTORE_BASE64"], validate=True)
except (binascii.Error, ValueError) as error:
    print("::error::ANDROID_KEYSTORE_BASE64 is not valid base64.")
    raise SystemExit(1) from error

if not keystore_bytes:
    print("::error::Decoded Android keystore is empty.")
    sys.exit(1)

android_dir = Path("android")
app_dir = android_dir / "app"
keystore_path = app_dir / "barberly-upload-key.jks"
properties_path = android_dir / "key.properties"
keystore_path.parent.mkdir(parents=True, exist_ok=True)
keystore_path.write_bytes(keystore_bytes)

properties = (
    "storePassword=" + values["ANDROID_KEYSTORE_PASSWORD"] + "\n"
    "keyPassword=" + values["ANDROID_KEY_PASSWORD"] + "\n"
    "keyAlias=" + values["ANDROID_KEY_ALIAS"] + "\n"
    "storeFile=barberly-upload-key.jks\n"
)
properties_path.write_text(properties, encoding="utf-8")

marker = "// BARBERLY protected CI release signing; credentials are supplied by GitHub Actions secrets."
kotlin_file = app_dir / "build.gradle.kts"
groovy_file = app_dir / "build.gradle"

kotlin_config = f"""
{marker}
android {{
    signingConfigs {{
        create("barberlyRelease") {{
            val signingProperties = Properties().apply {{
                load(FileInputStream(rootProject.file("key.properties")))
            }}
            keyAlias = signingProperties.getProperty("keyAlias")
            keyPassword = signingProperties.getProperty("keyPassword")
            storeFile = file(signingProperties.getProperty("storeFile"))
            storePassword = signingProperties.getProperty("storePassword")
        }}
    }}
    buildTypes {{
        getByName("release") {{
            signingConfig = signingConfigs.getByName("barberlyRelease")
        }}
    }}
}}
"""

groovy_config = f"""
{marker}
android {{
    signingConfigs {{
        barberlyRelease {{
            def signingProperties = new Properties()
            signingProperties.load(new FileInputStream(rootProject.file("key.properties")))
            keyAlias signingProperties['keyAlias']
            keyPassword signingProperties['keyPassword']
            storeFile file(signingProperties['storeFile'])
            storePassword signingProperties['storePassword']
        }}
    }}
    buildTypes {{
        release {{
            signingConfig signingConfigs.barberlyRelease
        }}
    }}
}}
"""

if kotlin_file.exists():
    original = kotlin_file.read_text(encoding="utf-8")
    if marker not in original:
        # Imports belong at the top of a Gradle Kotlin DSL script. Explicit
        # imports also avoid the Gradle java extension shadowing the package.
        imports = "import java.util.Properties\nimport java.io.FileInputStream\n\n"
        kotlin_file.write_text(imports + original.rstrip() + "\n\n" + kotlin_config, encoding="utf-8")
elif groovy_file.exists():
    original = groovy_file.read_text(encoding="utf-8")
    if marker not in original:
        groovy_file.write_text(original.rstrip() + "\n\n" + groovy_config, encoding="utf-8")
else:
    print("::error::Flutter Android Gradle file was not found; release signing was not configured.")
    sys.exit(1)

print("Android release signing configured using protected GitHub Actions secrets.")
