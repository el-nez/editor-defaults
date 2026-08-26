# shellcheck shell=bash
# Helpers for rendering .editorconfig from the TOML source.

toml_sections() {
  local file=$1
  awk '
    /^[[:space:]]*#/ { next }
    /^[[:space:]]*\[/ {
      line=$0
      start=index(line, "[")
      end=index(line, "]")
      if (start > 0 && end > start) {
        print substr(line, start + 1, end - start - 1)
      }
    }
  ' "$file"
}

toml_entries() {
  local file=$1
  local section=$2
  awk -v want="$section" '
    function trim(s) {
      sub(/^[[:space:]]+/, "", s)
      sub(/[[:space:]]+$/, "", s)
      return s
    }
    /^[[:space:]]*#/ { next }
    /^[[:space:]]*\[/ {
      line=$0
      start=index(line, "[")
      end=index(line, "]")
      if (start > 0 && end > start) {
        current=trim(substr(line, start + 1, end - start - 1))
      }
      next
    }
    current==want {
      eq=index($0, "=")
      if (eq == 0) next
      key=trim(substr($0, 1, eq - 1))
      val=trim(substr($0, eq + 1))
      if (key != "") print key, val
    }
  ' "$file"
}

section_glob() {
  local section=$1
  local glob
  case "$section" in
    profiles.defaults)
      glob='*'
      ;;
    profiles.*)
      glob=${section#profiles.}
      glob=${glob:1:${#glob}-2}
      ;;
    *)
      return 1
      ;;
  esac
  echo "$glob"
}

render_editorconfig() {
  local file=$1
  local section
  local glob
  local key
  local value
  echo 'root = true'
  while IFS= read -r section; do
    if ! glob=$(section_glob "$section"); then
      continue
    fi
    echo
    echo "[$glob]"
    while read -r key value; do
      if [ "${value:0:1}" = '"' ] && [ "${value: -1}" = '"' ]; then
        value=${value:1:${#value}-2}
      fi
      echo "$key = $value"
    done < <(toml_entries "$file" "$section")
  done < <(toml_sections "$file")
}

list_profiles() {
  local file=$1
  local section
  local glob
  while IFS= read -r section; do
    if glob=$(section_glob "$section"); then
      echo "$glob"
    fi
  done < <(toml_sections "$file")
}
