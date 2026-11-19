import tempfile
import unittest
from pathlib import Path

from configure_apk_installer import PERMISSION, configure


class ConfigureApkInstallerTests(unittest.TestCase):
    def test_adds_permission_before_application(self):
        with tempfile.TemporaryDirectory() as tmp:
            manifest = Path(tmp) / "AndroidManifest.xml"
            manifest.write_text(
                '<manifest xmlns:android="http://schemas.android.com/apk/res/android">\n'
                '  <application android:label="BARBERLY"></application>\n'
                '</manifest>\n',
                encoding="utf-8",
            )
            configure(manifest)
            result = manifest.read_text(encoding="utf-8")
            self.assertEqual(result.count(PERMISSION), 1)
            self.assertLess(result.index(PERMISSION), result.index("<application"))

    def test_is_idempotent(self):
        with tempfile.TemporaryDirectory() as tmp:
            manifest = Path(tmp) / "AndroidManifest.xml"
            manifest.write_text(
                f'<manifest>\n{PERMISSION}\n<application></application>\n</manifest>',
                encoding="utf-8",
            )
            configure(manifest)
            self.assertEqual(manifest.read_text(encoding="utf-8").count(PERMISSION), 1)

    def test_rejects_manifest_without_application(self):
        with tempfile.TemporaryDirectory() as tmp:
            manifest = Path(tmp) / "AndroidManifest.xml"
            manifest.write_text("<manifest></manifest>", encoding="utf-8")
            with self.assertRaises(ValueError):
                configure(manifest)


if __name__ == "__main__":
    unittest.main()
