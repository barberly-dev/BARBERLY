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

        events = re.findall(
            r"(?m)^[ \\t]+([A-Za-z_]+):[ \\t]*(?:#.*)?$",
            triggers,
        )
        self.assertEqual(events, ["workflow_dispatch"])


if __name__ == "__main__":
    unittest.main()
