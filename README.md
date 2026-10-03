# editor-defaults

Editor defaults for indentation and whitespace, kept in one TOML file and rendered into `.editorconfig`. The repository is meant to be copied into a dotfiles tree or checked out beside a project that needs predictable editor behavior.

## Behavior

- `editor-defaults.toml` is the source of truth for profile settings.
- `profiles.defaults` renders as the `[*]` section.
- Quoted profile keys such as `profiles."*.py"` render as `[*.py]`.
- String values lose TOML quotes when rendered; booleans and integers pass through unchanged.
- The renderer preserves section order from the TOML file.
- `check` compares the rendered output with `.editorconfig` and exits non-zero on drift.

## Usage

Render to stdout:

```sh
bin/editor-defaults.sh render
```

Write the tracked `.editorconfig`:

```sh
bin/editor-defaults.sh apply
```

List profile globs:

```sh
bin/editor-defaults.sh list
```

Compare generated output with the tracked file:

```sh
bin/editor-defaults.sh check
```

Use alternate paths when testing a branch:

```sh
bin/editor-defaults.sh apply --config ./editor-defaults.toml --target /tmp/editorconfig
```

## Notes

The renderer handles the small TOML subset used here: tables, quoted keys, strings, integers, and booleans. Inline comments and nested tables beyond `profiles.*` are not part of the contract. Values are written in file order, so changes to order show up as diffs.

## Tests

```sh
tests/run.sh
```
