#!/usr/bin/env bash
set -euo pipefail

root_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cd "$root_dir"

mapfile -t profiles < <(bin/editor-defaults.sh list)
expected=( '*' '*.py' '*.go' 'Makefile' '*.md' )

if [ "${#profiles[@]}" -ne "${#expected[@]}" ]; then
  echo 'unexpected profile count' >&2
  exit 1
fi

for index in "${!expected[@]}"; do
  if [ "${profiles[$index]}" != "${expected[$index]}" ]; then
    echo "unexpected profile at index $index" >&2
    exit 1
  fi
done

echo 'profile order ok'
