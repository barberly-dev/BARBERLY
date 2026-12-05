from pathlib import Path
import unittest


WORKFLOW = (
    Path(__file__).resolve().parents[1]
    / "workflows"
    / "publish-android-update.yml"
)


class PublishWorkflowSafetyTests(unittest.TestCase):
    def test_only_approved_candidate_branches_or_manual_dispatch_are_allowed(self):
        source = WORKFLOW.read_text(encoding="utf-8")
        triggers = source.split("\npermissions:", maxsplit=1)[0]

        self.assertIn("  push:\n    branches: [work/2.0.0-release-hardening, work/2.0.0-first-professional-candidate, work/2.0.0-ui-polish]", triggers)
        self.assertIn("  workflow_dispatch:\n    inputs:", triggers)
        self.assertNotIn("\n  schedule:", triggers)
        self.assertNotIn("\n  pull_request:", triggers)

    def test_release_uses_the_new_signing_key_without_legacy_update_checks(self):
        source = WORKFLOW.read_text(encoding="utf-8")
        self.assertIn("ANDROID_KEYSTORE_BASE64", source)
        self.assertIn("keytool -exportcert", source)
        self.assertIn("Both APK signatures match the protected BARBERLY 2.0.0 signing certificate.", source)
        self.assertNotIn("V1.1.4", source)
        self.assertNotIn("boufatis-school-pass", source)
        self.assertNotIn("94f4ec81", source)
        self.assertNotIn("e8c46114", source)

    def test_public_release_requires_explicit_owner_opt_in(self):
        source = WORKFLOW.read_text(encoding="utf-8")
        self.assertIn("publish_release:", source)
        self.assertIn("default: false", source)
        self.assertIn("inputs.publish_release == true", source)
        self.assertIn("github.event_name == 'push'", source)
        self.assertIn("github.ref == 'refs/heads/work/2.0.0-first-professional-candidate'", source)
        self.assertIn("github.event.head_commit.message == 'BARBERLY 2.0.0 FINAL RELEASE AUTHORIZED 2026-12-05'", source)


if __name__ == "__main__":
    unittest.main()
