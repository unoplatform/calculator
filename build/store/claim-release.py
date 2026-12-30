"""Stops the release of a build when that of a newer one already started, and tags this one."""
import os
import sys

from tagged_builds import tagged_builds

TAG = "released"

released = tagged_builds(TAG, 1)
if released and released[0]["id"] > int(os.environ["BUILD_BUILDID"]):
    print(f"##vso[task.logissue type=error]The release of the newer build {released[0]['buildNumber']} already started. "
          f"To release this one anyway, remove the '{TAG}' tag from that build.")
    sys.exit(1)
print(f"##vso[build.addbuildtag]{TAG}")
