"""keep-previous-site-files.py <site folder> <tag of the deployed builds>

Adds the versioned files of the last deployments to the site, because browsers that
still run one of them keep asking for its files.
"""
import io
import json
import os
import pathlib
import sys
import zipfile

from tagged_builds import get, project_url, tagged_builds

ARTIFACT = "Uno-Calculator-wasm"
DEPLOYMENTS = 4


def deployed_builds(tag):
    # One more, because a retried job finds its own build
    ids = [str(build["id"]) for build in tagged_builds(tag, DEPLOYMENTS + 1)]
    return [i for i in ids if i != os.environ["BUILD_BUILDID"]][:DEPLOYMENTS]


def add_missing_files(site, archive):
    added = 0
    for entry in archive.infolist():
        parts = pathlib.PurePosixPath(entry.filename).parts
        start = next((i for i, part in enumerate(parts) if part == "_framework" or part.startswith("package_")), None)
        if entry.is_dir() or start is None or ".." in parts:
            continue
        target = site.joinpath(*parts[start:])
        # Files such as _framework/dotnet.js have the same name in every version
        if not target.exists():
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(archive.read(entry))
            added += 1
    return added


if __name__ == "__main__":
    site, tag = pathlib.Path(sys.argv[1]), sys.argv[2]
    for build in deployed_builds(tag):
        artifacts = json.loads(get(f"{project_url}/_apis/build/builds/{build}/artifacts?api-version=7.1"))["value"]
        url = next((a["resource"]["downloadUrl"] for a in artifacts if a["name"] == ARTIFACT), None)
        if url is None:
            print(f"Build {build} no longer has its files")
            continue
        with zipfile.ZipFile(io.BytesIO(get(url))) as archive:
            print(f"Build {build}: added {add_missing_files(site, archive)} files")
