"""Tests for fail-closed Firebase Android build configuration validation."""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).with_name("verify-firebase-build-config.py")
API_KEY = "test-api-key-value-that-must-not-be-logged"
SENDER_ID = "1234567890"
APP_ID = "1:1234567890:android:abcdef0123456789"


class VerifyFirebaseBuildConfigTests(unittest.TestCase):
    def run_script(self, overrides: dict[str, str] | None = None):
        env = os.environ.copy()
        for name in (
            "FIREBASE_API_KEY",
            "FIREBASE_MESSAGING_SENDER_ID",
            "FIREBASE_PROJECT_ID",
            "FIREBASE_APP_ID",
        ):
            env.pop(name, None)
        env.update({
            "FIREBASE_API_KEY": API_KEY,
            "FIREBASE_MESSAGING_SENDER_ID": SENDER_ID,
            "FIREBASE_PROJECT_ID": "barberly-1f089",
            "FIREBASE_APP_ID": APP_ID,
        })
        if overrides:
            env.update(overrides)
        with tempfile.TemporaryDirectory() as cwd:
            return subprocess.run(
                [sys.executable, str(SCRIPT)],
                cwd=cwd,
                env=env,
                text=True,
                capture_output=True,
                check=False,
            )

    def test_accepts_valid_customer_or_barber_android_app_id(self):
        result = self.run_script()
        self.assertEqual(result.returncode, 0, result.stderr + result.stdout)
        self.assertIn("values withheld", result.stdout)
        self.assertNotIn(API_KEY, result.stdout + result.stderr)

    def test_uses_the_documented_project_id_default(self):
        result = self.run_script({"FIREBASE_PROJECT_ID": ""})
        self.assertEqual(result.returncode, 0, result.stderr + result.stdout)

    def test_fails_when_a_required_firebase_value_is_missing(self):
        result = self.run_script({"FIREBASE_API_KEY": ""})
        self.assertEqual(result.returncode, 1)
        self.assertIn("FIREBASE_API_KEY", result.stdout)
        self.assertNotIn(API_KEY, result.stdout + result.stderr)

    def test_rejects_a_different_firebase_project(self):
        result = self.run_script({"FIREBASE_PROJECT_ID": "another-project"})
        self.assertEqual(result.returncode, 1)
        self.assertIn("configured BARBERLY project", result.stdout)

    def test_rejects_an_app_id_from_a_different_sender(self):
        result = self.run_script({
            "FIREBASE_APP_ID": "1:9999999999:android:abcdef0123456789",
        })
        self.assertEqual(result.returncode, 1)
        self.assertIn("Messaging Sender ID", result.stdout)

    def test_rejects_a_non_numeric_sender_id(self):
        result = self.run_script({"FIREBASE_MESSAGING_SENDER_ID": "sender"})
        self.assertEqual(result.returncode, 1)
        self.assertIn("only digits", result.stdout)


if __name__ == "__main__":
    unittest.main()
