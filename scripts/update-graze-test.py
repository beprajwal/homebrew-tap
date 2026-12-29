"""Exercise the updater offline against copies of the real installers."""
from pathlib import Path
import hashlib
import os
import runpy
import tempfile
import unittest

module = runpy.run_path("scripts/update-graze.py")
files = module["FILES"]
original = {p: p.read_text() for p in files.values()}


def release(v):
    assets, blobs, checks = [], {}, []
    def add(name, data):
        url = f"{module['BASE']}/v{v}/{name}"
        digest = hashlib.sha256(data).hexdigest()
        assets.append(dict(name=name, browser_download_url=url, state="uploaded",
                           size=len(data), digest="sha256:" + digest))
        blobs[url] = data
        checks.append(f"{digest}  {name}\n")
    for platform in files:
        add(f"graze-{v}-{platform}.tar.xz", platform.encode())
    add("SHA256SUMS", "".join(checks).encode())
    return dict(tag_name="v"+v, draft=False, prerelease=False, assets=assets), blobs


class TestUpdate(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.addCleanup(os.chdir, Path.cwd())
        os.chdir(tmp.name)
        for path, text in original.items():
            path.parent.mkdir()
            path.write_text(text)

    def test_upgrade_and_repeat(self):
        meta, data = release("999.2.3")
        for _ in range(2):
            module["update"](meta, data.__getitem__)
        for p in original:
            self.assertIn('version "999.2.3"', p.read_text())
        linux = files["linux-x86_64"]
        text = linux.read_text()
        self.assertIn("v999.2.3/graze-999.2.3-linux", text)
        self.assertNotIn("  revision ", text)
        self.assertEqual(text.split("  resource ")[1], original[linux].split("  resource ")[1])

    def test_bad_release_cannot_partially_update(self):
        for case in ["downgrade", "corrupt", "missing", "manifest", "prerelease", "replacement"]:
            meta, data = release("0.0.0" if case == "downgrade" else "999.2.3")
            linux = meta["assets"][1]
            if case == "corrupt":
                data[linux["browser_download_url"]] = b"x" * linux["size"]
            elif case == "missing":
                meta["assets"].pop(1)
            elif case == "manifest":
                linux["digest"] = "sha256:" + hashlib.sha256(b"x" * linux["size"]).hexdigest()
                data[linux["browser_download_url"]] = b"x" * linux["size"]
            elif case == "prerelease":
                meta["prerelease"] = True
            elif case == "replacement":
                meta, data = release(next(iter(original.values())).split('version "')[1].split('"')[0])
            with self.assertRaises((KeyError, ValueError), msg=case):
                module["update"](meta, data.__getitem__)
            for p in original:
                self.assertEqual(p.read_text(), original[p])


if __name__ == "__main__":
    unittest.main()
