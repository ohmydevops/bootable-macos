"""Run the embedded IPSW reader on tiny offline fixtures, without the restore menu."""
import plistlib
import re
import subprocess
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

SCRIPT = (Path(__file__).resolve().parents[1] / "mac-restore.sh").read_text(encoding="utf-8")
READER = SCRIPT.split("<<'PYINFO'\n")[1].split("\nPYINFO")[0]


class ArchiveTests(unittest.TestCase):
    def test_syntax(self):
        for tag, code in re.findall(r"<<'(PY\w*)'\n(.*?)\n\1\n", SCRIPT, re.S):
            compile(code, tag, "exec")

    def test_archives(self):
        cases = [
            ("UniversalMac_26.6.2_25G83_Restore.ipsw", "Mac16,1", 0, "Filename: macOS 26.6.2 25G83"),
            ("new name.ipsw", "Mac16,1", 0, "unfamiliar filename"),
            ("UniversalMac_26.1_25G83_Restore.ipsw", "Mac16,1", 0, "differs from archive"),
            ("phone.ipsw", "iPhone1,1", 1, "Cannot read"),
            ("broken.ipsw", None, 1, "Cannot read"),
        ]
        with tempfile.TemporaryDirectory() as tmp:
            for name, model, status, message in cases:
                with self.subTest(name=name):
                    path = Path(tmp) / name
                    if model:
                        data = dict(ProductVersion="26.6.2", ProductBuildVersion="25G83",
                                    SupportedProductTypes=[model])
                        with zipfile.ZipFile(path, "w") as archive:
                            archive.writestr("BuildManifest.plist", plistlib.dumps(data))
                    else:
                        path.write_bytes(b"partial download")
                    result = subprocess.run([sys.executable, "-I", "-", str(path)], input=READER,
                                            capture_output=True, text=True, timeout=10)
                    self.assertEqual(result.returncode, status)
                    self.assertIn(message, result.stdout + result.stderr)


if __name__ == "__main__":
    unittest.main()
