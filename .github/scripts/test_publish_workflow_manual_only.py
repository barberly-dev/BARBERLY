from pathlib import Path
import unittest


WORKFLOW = (
    Path(__file__).resolve().parents[1]
    / "workflows"
    / "publish-android-update.yml"
)


class PublishWorkflowSafetyTests(unittest.TestCase):
    def test_workflow_runs_only_when_manually_dispatched(self):
        source = WORKFLOW.read_text(encoding="utf-8")
        triggers = source.split("\npermissions:", maxsplit=1)[0]

        self.assertIn("  workflow_dispatch:\n    inputs:", triggers)
        self.assertNotIn("\n  push:", triggers)
        self.assertNotIn("\n  schedule:", triggers)

    def test_release_publication_requires_explicit_opt_in(self):
        source = WORKFLOW.read_text(encoding="utf-8")
        self.assertIn("publish_release:", source)
        self.assertIn("default: false", source)
        self.assertIn("if: ${{ inputs.publish_release == true }}", source)


if __name__ == "__main__":
    unittest.main()
