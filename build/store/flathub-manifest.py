"""flathub-manifest.py <snap file> <architecture> <version>

Points the Flathub manifest in the current folder at the edge revision of a snap.
"""
import datetime
import hashlib
import json
import re
import sys
import time
import urllib.request

INFO_URL = "https://api.snapcraft.io/v2/snaps/info/uno-calculator?fields=version,download"
FLATPAK_ARCHITECTURES = {"amd64": "x86_64", "arm64": "aarch64"}


def edge_url(arch, version):
    # A new revision can take a few minutes to show up
    for _ in range(20):
        request = urllib.request.Request(INFO_URL, headers={"Snap-Device-Series": "16"})
        with urllib.request.urlopen(request) as response:
            for entry in json.load(response)["channel-map"]:
                channel = entry["channel"]
                if (channel["name"], channel["architecture"], entry["version"]) == ("edge", arch, version):
                    return entry["download"]["url"]
        time.sleep(30)
    sys.exit(f"Version {version} for {arch} is not in the edge channel.")


def update_manifest(text, flatpak_arch, url, sha256):
    pattern = rf"(only-arches: \[{flatpak_arch}\]\n\s+url: )\S+(\n\s+sha256: )\S+"
    text, count = re.subn(pattern, rf"\g<1>{url}\g<2>{sha256}", text)
    if count != 1:
        sys.exit(f"Expected one {flatpak_arch} source in the manifest, found {count}.")
    # The snap of 1.2.9, which the manifest was written for, had another executable
    return text.replace("Calculator.Skia.Gtk", "Calculator")


def update_metadata(text, version, date):
    if f'version="{version}"' in text:
        return text
    entry = f'<release date="{date}" version="{version}" />'
    if text.count("<releases>\n") != 1:
        sys.exit("Expected one <releases> element in the metadata.")
    return text.replace("<releases>\n", f"<releases>\n    {entry}\n")


def rewrite(path, update):
    with open(path, encoding="utf-8", newline="") as file:
        text = file.read()
    with open(path, "w", encoding="utf-8", newline="") as file:
        file.write(update(text))


if __name__ == "__main__":
    snap, arch, version = sys.argv[1:]
    with open(snap, "rb") as file:
        sha256 = hashlib.file_digest(file, "sha256").hexdigest()
    url = edge_url(arch, version)
    rewrite("uno.platform.uno-calculator.yaml", lambda t: update_manifest(t, FLATPAK_ARCHITECTURES[arch], url, sha256))
    today = datetime.date.today().isoformat()
    rewrite("uno.platform.uno-calculator.appdata.xml", lambda t: update_metadata(t, version, today))
