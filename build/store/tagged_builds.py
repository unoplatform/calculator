"""Azure DevOps requests shared by the publishing scripts."""
import json
import os
import urllib.parse
import urllib.request

project_url = os.environ["SYSTEM_TEAMFOUNDATIONCOLLECTIONURI"] + urllib.parse.quote(os.environ["SYSTEM_TEAMPROJECT"])


def get(url):
    request = urllib.request.Request(url, headers={"Authorization": "Bearer " + os.environ["SYSTEM_ACCESSTOKEN"]})
    with urllib.request.urlopen(request) as response:
        return response.read()


def tagged_builds(tag, count):
    """The newest builds of this pipeline and branch that have the tag, whatever their result."""
    query = urllib.parse.urlencode({
        "definitions": os.environ["SYSTEM_DEFINITIONID"],
        "branchName": os.environ["BUILD_SOURCEBRANCH"],
        "tagFilters": tag,
        "statusFilter": "all",
        "queryOrder": "queueTimeDescending",
        "$top": count,
        "api-version": "7.1",
    })
    return json.loads(get(f"{project_url}/_apis/build/builds?{query}"))["value"]
