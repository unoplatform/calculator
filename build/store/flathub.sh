#!/usr/bin/env bash
# flathub.sh upload|release <folder with .snap files>
set -euo pipefail
shopt -s nullglob

repo=flathub/uno.platform.uno-calculator
branch=uno-calculator-release
scripts="$(cd "$(dirname "$0")" && pwd)"
snaps=("$2"/*.snap)
fail() { echo "##vso[task.logissue type=error]$1"; exit 1; }
[[ ${#snaps[@]} -gt 0 ]] || fail "No .snap file in $2"
read -r _ version < <("$scripts/snap-info.sh" "${snaps[0]}")
title="Update to $version"

if [[ "$1" == upload ]]; then
  work="$(mktemp -d)"
  gh auth setup-git
  gh repo clone "$repo" "$work"
  cd "$work"
  git checkout -B "$branch"
  for snap in "${snaps[@]}"; do
    python3 "$scripts/flathub-manifest.py" "$snap" $("$scripts/snap-info.sh" "$snap")
  done
  git diff --quiet && { echo "The manifest already points at $version"; exit 0; }
  git -c user.name='Uno Platform CI' -c user.email='info@platform.uno' commit -am "$title"
  git push --force origin "$branch"
  if [[ -n "$(gh pr list -R "$repo" --head "$branch" --json number,isCrossRepository --jq '.[] | select(.isCrossRepository | not) | .number')" ]]; then
    gh pr edit "$branch" -R "$repo" --title "$title"
  else
    gh pr create -R "$repo" --head "$branch" --title "$title" --body "Uno Calculator $version, from the snap in the edge channel."
  fi
  exit 0
fi

commit="$(gh pr view "$branch" -R "$repo" --json state,headRefOid --jq 'select(.state == "OPEN") | .headRefOid')"
[[ -n "$commit" ]] || fail "There is no open Flathub pull request."
manifest="$(gh api "repos/$repo/contents/uno.platform.uno-calculator.yaml?ref=$commit" -H 'Accept: application/vnd.github.raw')"
for snap in "${snaps[@]}"; do
  [[ "$manifest" == *"$(sha256sum "$snap" | cut -d ' ' -f 1)"* ]] || fail "The Flathub pull request does not contain $(basename "$snap"). A newer build replaced it, so release that one instead."
done
gh pr checks "$branch" -R "$repo" || fail "The Flathub test build of $version has not passed."
gh pr merge "$branch" -R "$repo" --merge --match-head-commit "$commit"
