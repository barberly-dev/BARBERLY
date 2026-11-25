"""Tests for the optional Android release-signing setup script."""
from __future__ import annotations

import base64
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).with_name("configure-android-signing.py")
SIGNING_ENV = {
    "ANDROID_KEYSTORE_BASE64": base64.b64encode(b"test-keystore-bytes").decode("ascii"),
    "ANDROID_KEYSTORE_PASSWORD": "test-store-password",
    "ANDROID_KEY_ALIAS": "test-alias",
    "ANDROID_KEY_PASSWORD": "test-key-password",
}


class ConfigureAndroidSigningTests(unittest.TestCase):
    def run_script(self, root: Path, overrides: dict[str, str] | None = None):
        env = os.environ.copy()
        for name in SIGNING_ENV:
            env.pop(name, None)
        env.pop("REQUIRE_ANDROID_RELEASE_SIGNING", None)
        env.update(overrides if overrides is not None else SIGNING_ENV)
        return subprocess.run(
            [sys.executable, str(SCRIPT)],
            cwd=root,
            env=env,
            text=True,
            capture_output=True,
            check=False,
        )

    def test_kotlin_dsl_signing_imports_are_at_file_start_and_idempotent(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            app = root / "android" / "app"
            app.mkdir(parents=True)
            gradle_file = app / "build.gradle.kts"
            gradle_file.write_text(
                'plugins { id("com.android.application") }\nandroid { }\n',
                encoding="utf-8",
            )

            first = self.run_script(root)
            self.assertEqual(first.returncode, 0, first.stderr + first.stdout)
            generated = gradle_file.read_text(encoding="utf-8")
            self.assertTrue(generated.startswith(
                "import java.util.Properties\nimport java.io.FileInputStream\n"
            ))
            self.assertIn('val signingProperties = Properties().apply {', generated)
            self.assertIn('load(FileInputStream(rootProject.file("key.properties")))', generated)
            self.assertNotIn("java.util.Properties()", generated)
            self.assertLess(generated.index("import java.util.Properties"),
                            generated.index("plugins {"))
            self.assertEqual(
                (root / "android" / "app" / "barberly-upload-key.jks").read_bytes(),
                b"test-keystore-bytes",
            )
            self.assertEqual(
                (root / "android" / "key.properties").read_text(encoding="utf-8"),
                "storePassword=test-store-password\n"
                "keyPassword=test-key-password\n"
                "keyAlias=test-alias\n"
                "storeFile=barberly-upload-key.jks\n",
            )

            second = self.run_script(root)
            self.assertEqual(second.returncode, 0, second.stderr + second.stdout)
            self.assertEqual(
                gradle_file.read_text(encoding="utf-8").count(
                    "// BARBERLY protected CI release signing;"
                ),
                1,
            )

    def test_groovy_gradle_file_remains_supported(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            app = root / "android" / "app"
            app.mkdir(parents=True)
            gradle_file = app / "build.gradle"
            gradle_file.write_text("plugins { id 'com.android.application' }\n", encoding="utf-8")

            result = self.run_script(root)
            self.assertEqual(result.returncode, 0, result.stderr + result.stdout)
            generated = gradle_file.read_text(encoding="utf-8")
            self.assertIn("new Properties()", generated)
            self.assertIn("signingConfig signingConfigs.barberlyRelease", generated)

    def test_missing_secrets_fail_when_release_signing_is_required(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            (root / "android" / "app").mkdir(parents=True)
            result = self.run_script(root, {
                "REQUIRE_ANDROID_RELEASE_SIGNING": "true",
            })
            self.assertEqual(result.returncode, 1)
            self.assertIn("Stable Android release signing is required", result.stdout)
            self.assertFalse((root / "android" / "app" / "barberly-upload-key.jks").exists())

    def test_partial_secrets_fail_without_writing_keystore(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            (root / "android" / "app").mkdir(parents=True)
            result = self.run_script(root, {
                "ANDROID_KEYSTORE_BASE64": SIGNING_ENV["ANDROID_KEYSTORE_BASE64"],
            })
            self.assertEqual(result.returncode, 1)
            self.assertIn("Incomplete Android signing configuration", result.stdout)
            self.assertFalse((root / "android" / "app" / "barberly-upload-key.jks").exists())

    def test_invalid_base64_fails_closed(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            (root / "android" / "app").mkdir(parents=True)
            env = dict(SIGNING_ENV)
            env["ANDROID_KEYSTORE_BASE64"] = "not base64!"
            result = self.run_script(root, env)
            self.assertEqual(result.returncode, 1)
            self.assertIn("is not valid base64", result.stdout)
            self.assertFalse((root / "android" / "app" / "barberly-upload-key.jks").exists())


if __name__ == "__main__":
    unittest.main()
