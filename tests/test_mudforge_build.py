import hashlib
import json
import pathlib
import shutil
import subprocess
import sys
import tempfile
import unittest
import zipfile


ROOT = pathlib.Path(__file__).resolve().parent.parent


class MudforgeBuildTest(unittest.TestCase):
    def test_package_and_offer_are_consistent_and_reproducible(self):
        with tempfile.TemporaryDirectory() as tmp:
            target = pathlib.Path(tmp)
            for name in ("build.py", "VERSION", "efferdland.lua", "seite.html"):
                shutil.copy(ROOT / "mudforge" / name, target / name)

            def build():
                subprocess.run([sys.executable, target / "build.py"], check=True, capture_output=True)

            build()
            package = (target / "Efferdland.mfp").read_bytes()
            offer = json.loads((target / "offer.json").read_text(encoding="utf-8"))
            version = (target / "VERSION").read_text().strip()
            self.assertEqual(offer["sha256"], hashlib.sha256(package).hexdigest())
            self.assertEqual(offer["version"], version)
            self.assertEqual(offer["client"], "MudForge")
            self.assertIn(f"paket-mudforge-v{version}/", offer["url"])
            with zipfile.ZipFile(target / "Efferdland.mfp") as bundle:
                self.assertEqual(set(bundle.namelist()), {
                    "package.json", "layout.json", "settings.json",
                    "plugins/manifest.json", "plugins/efferdland.lua",
                })
                metadata = json.loads(bundle.read("package.json"))
                manifest = json.loads(bundle.read("plugins/manifest.json"))
                self.assertEqual(metadata["plugins"], [manifest[0]["id"]])
                self.assertEqual(metadata["version"], version)
                self.assertEqual(manifest[0]["version"], version)
                plugin = bundle.read("plugins/efferdland.lua").decode("utf-8")
                self.assertNotIn("@SEITE@", plugin)
                self.assertIn((target / "seite.html").read_text(encoding="utf-8"), plugin)

            build()
            self.assertEqual((target / "Efferdland.mfp").read_bytes(), package)

    def test_rejects_mismatched_plugin_version(self):
        with tempfile.TemporaryDirectory() as tmp:
            target = pathlib.Path(tmp)
            for name in ("build.py", "efferdland.lua", "seite.html"):
                shutil.copy(ROOT / "mudforge" / name, target / name)
            (target / "VERSION").write_text("2.0.0\n", encoding="utf-8")
            result = subprocess.run([sys.executable, target / "build.py"], capture_output=True, text=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("stimmt nicht", result.stderr)


if __name__ == "__main__":
    unittest.main()
