#!/usr/bin/env bash
# Prints "<architecture> <version>" for a .snap file.
set -euo pipefail

yaml="$(unsquashfs -cat "$1" meta/snap.yaml)"
python3 -I - "$yaml" <<'PY'
import sys, yaml
snap = yaml.safe_load(sys.argv[1])
print(snap["architectures"][0], snap["version"])
PY
