from pathlib import Path
import re
import unittest


WORKFLOW = (
    Path(__file__).resolve().parents[1]
    / "workflows"
    / "publish-android-update.yml"
)


class PublishWorkflowSafetyTests(unittest.TestCase):
    def test_publishing_is_limited_to_the_approved_release_branch(self):
        source = WORKFLOW.read_text(encoding="utf-8")
        triggers = source.split("\\npermissions:", maxsplit=1)[0]

        self.assertRegex(
            triggers,
            r"(?m)^  push:\\s*\\n    branches: \\[release/2\\.0\\.0-integrated\\]$",
        )
        self.assertRegex(triggers, r"(?m)^  workflow_dispatch:$")
        self.assertNotRegex(triggers, r"(?m)^    branches: \\[.*\\bmain\\b")


if __name__ == "__main__":
    unittest.main()
