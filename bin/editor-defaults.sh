#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root_dir=$(cd -- "$script_dir/.." && pwd)
# shellcheck source=../lib/render.sh
. "$root_dir/lib/render.sh"

config_file=${EDITOR_DEFAULTS_CONFIG:-"$root_dir/editor-defaults.toml"}
target_file=${EDITOR_DEFAULTS_TARGET:-"$root_dir/.editorconfig"}

usage() {
  cat <<'USAGE'
Usage: editor-defaults <render|apply|check|list> [--config PATH] [--target PATH]

  render   Print the generated .editorconfig to stdout
  apply    Write the generated .editorconfig to the target path
  check    Compare generated output with the target path
  list     Print profile globs from the TOML source
USAGE
}

need_value() {
  if [ "$#" -lt 2 ]; then
    echo "missing value for $1" >&2
    exit 2
  fi
}

cmd=${1:-render}
if [ "$#" -gt 0 ]; then
  shift
fi

case "$cmd" in
  -h|--help)
    usage
    exit 0
    ;;
esac

while [ "$#" -gt 0 ]; do
  case "$1" in
    --config)
      need_value "$@"
      config_file=$2
      shift 2
      ;;
    --target)
      need_value "$@"
      target_file=$2
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "unknown option: $1" >&2
      exit 2
      ;;
  esac
done

case "$cmd" in
  render)
    render_editorconfig "$config_file"
    ;;
  apply)
    render_editorconfig "$config_file" > "$target_file"
    ;;
  list)
    list_profiles "$config_file"
    ;;
  check)
    tmp_file=$(mktemp)
    trap 'rm -f "$tmp_file"' EXIT
    render_editorconfig "$config_file" > "$tmp_file"
    if cmp -s "$tmp_file" "$target_file"; then
      echo "editorconfig matches $target_file"
    else
      diff -u "$target_file" "$tmp_file" || true
      exit 1
    fi
    ;;
  *)
    usage >&2
    exit 2
    ;;
esac
