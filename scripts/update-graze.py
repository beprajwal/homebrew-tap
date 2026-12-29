"""Update both installers from one complete, verified Graze release."""
import hashlib
import json
import re
import subprocess
from pathlib import Path

REPO = "beprajwal/graze"
BASE = f"https://github.com/{REPO}/releases/download"
FILES = {"macos-arm64": Path("Casks/graze.rb"), "linux-x86_64": Path("Formula/graze-linux.rb")}
LIMIT = 5 * 1024 * 1024


def version(text):
    if not re.fullmatch(r"(?:0|[1-9][0-9]*)(?:\.(?:0|[1-9][0-9]*)){2}", text):
        raise ValueError("Expected stable x.y.z")
    return tuple(map(int, text.split(".")))


def fetch(url):
    return subprocess.check_output(["curl", "--fail", "--silent", "--show-error", "--location",
                                    "--proto", "=https", "--max-time", "45", "--retry", "3",
                                    "--max-filesize", str(LIMIT), url])


def update(release, read=fetch):
    tag = release["tag_name"]
    if not tag.startswith("v") or release["draft"] or release["prerelease"]:
        raise ValueError("Only stable releases can be installed")
    new = tag[1:]
    latest = version(new)
    assets = {a["name"]: a for a in release["assets"]}

    def verified(name):
        asset = assets[name]
        url = f"{BASE}/{tag}/{name}"
        if (asset["browser_download_url"] != url or asset["state"] != "uploaded"
                or not 0 < asset["size"] < LIMIT):
            raise ValueError(f"Unexpected asset metadata for {name}")
        data = read(url)
        digest = hashlib.sha256(data).hexdigest()
        if len(data) != asset["size"] or "sha256:" + digest != asset["digest"]:
            raise ValueError(f"GitHub digest mismatch for {name}")
        return data, digest

    manifest = verified("SHA256SUMS")[0].decode("ascii").splitlines()
    if len(manifest) != len(FILES):
        raise ValueError("Unexpected checksum manifest")
    pending = {}
    for platform, path in FILES.items():
        original = path.read_text()
        old = re.search(r'^  version "([^"]+)"$', original, re.M)[1]
        current = version(old)
        if latest < current:
            raise ValueError("Refusing downgrade")
        name = f"graze-{new}-{platform}.tar.xz"
        digest = verified(name)[1]
        if f"{digest}  {name}" not in manifest:
            raise ValueError(f"Checksum mismatch for {name}")
        installed = re.search(r'^  sha256 "([0-9a-f]{64})"$', original, re.M)[1]
        if current == latest:
            if installed != digest:
                raise ValueError(f"Refusing replacement of {tag}")
            continue
        content = original.replace(f'version "{old}"', f'version "{new}"', 1)
        content = content.replace(installed, digest, 1)
        if platform == "linux-x86_64":
            previous = f"{BASE}/v{old}/graze-{old}-{platform}.tar.xz"
            if previous not in content:
                raise ValueError("Unexpected formula URL")
            content = content.replace(previous, f"{BASE}/{tag}/{name}", 1)
            content = re.sub(r"^  revision [0-9]+\n", "", content, flags=re.M)
        pending[path] = content
    for path, content in pending.items():
        path.write_text(content)
    print(f"Verified {tag}, updated {len(pending)} installers")


if __name__ == "__main__":
    update(json.loads(subprocess.check_output(["gh", "api", f"repos/{REPO}/releases/latest"])))
