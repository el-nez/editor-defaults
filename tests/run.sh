#!/usr/bin/env bash
set -euo pipefail

root_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cd "$root_dir"

tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

python3 - "$root_dir/editor-defaults.toml" <<'PY'
import sys
import tomllib

with open(sys.argv[1], 'rb') as handle:
    data = tomllib.load(handle)

assert data['version'] == 1
assert data['profiles']['defaults']['indent_size'] == 2
assert data['profiles']['*.py']['indent_size'] == 4
PY

bin/editor-defaults.sh render > "$tmp_dir/rendered.editorconfig"
diff -u .editorconfig "$tmp_dir/rendered.editorconfig"

bin/editor-defaults.sh check

profiles=$(bin/editor-defaults.sh list)
case "$profiles" in
  *"*.py"*) ;;
  *) echo 'missing python profile' >&2; exit 1 ;;
esac

bin/editor-defaults.sh apply --target "$tmp_dir/applied.editorconfig"
diff -u .editorconfig "$tmp_dir/applied.editorconfig"

tests/list_profiles.sh

echo 'all tests passed'
