#!/usr/bin/env bash
# snap.sh upload|release <folder with .snap files>
set -euo pipefail
shopt -s nullglob

phase="$1"
snaps=("$2"/*.snap)
[[ ${#snaps[@]} -gt 0 ]] || { echo "##vso[task.logissue type=error]No .snap file in $2"; exit 1; }

for snap in "${snaps[@]}"; do
  read -r arch version < <("$(dirname "$0")/snap-info.sh" "$snap")
  # Columns: revision, upload date, architectures, version, channels
  revision="$(snapcraft revisions uno-calculator --arch "$arch" | awk -v v="$version" '$4 == v && !r { r = $1 } END { print r }')"

  if [[ "$phase" == release ]]; then
    [[ -n "$revision" ]] || { echo "##vso[task.logissue type=error]No $arch revision of version $version in the Snap Store"; exit 1; }
    snapcraft release uno-calculator "$revision" stable
  elif [[ -n "$revision" ]]; then
    # A retried job: the store rejects a second upload of the same file
    snapcraft release uno-calculator "$revision" edge
  else
    snapcraft upload --release=edge "$snap"
  fi
done
