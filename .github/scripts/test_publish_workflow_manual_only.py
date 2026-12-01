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

    def test_public_release_requires_explicit_manual_opt_in(self):
        source = WORKFLOW.read_text(encoding="utf-8")
        self.assertIn("publish_release:", source)
        self.assertIn("default: false", source)
        self.assertIn("if: ${{ inputs.publish_release == true }}", source)


if __name__ == "__main__":
    unittest.main()
