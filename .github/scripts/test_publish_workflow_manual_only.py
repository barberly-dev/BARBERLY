from pathlib import Path
import re
import unittest


WORKFLOW = (
    Path(__file__).resolve().parents[1]
    / "workflows"
    / "publish-android-update.yml"
)


class PublishWorkflowSafetyTests(unittest.TestCase):
    def test_android_release_publishing_is_manual_only(self):
        source = WORKFLOW.read_text(encoding="utf-8")
        triggers = source.split("\npermissions:", maxsplit=1)[0]

        self.assertRegex(
            triggers,
            re.compile(r"(?m)^on:\s*\n\s+workflow_dispatch:\s*(?:\n|$)"),
        )
        self.assertNotRegex(
            triggers,
            re.compile(r"(?m)^\s+(?:push|pull_request|schedule):"),
        )


if __name__ == "__main__":
    unittest.main()
