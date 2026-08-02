# editor-defaults

Editor whitespace defaults kept as data. The single source of truth is
`editorconfig.toml`; `scripts/render.sh` turns it into a plain
`.editorconfig` document, so the committed defaults can be audited and
regenerated instead of being edited in two places.

## Problem

Mixed indentation in a repository is usually a policy problem rather
than a tooling one. Most editors read `.editorconfig` directly, but the
file itself drifts: tabs creep into YAML, Makefiles lose their tabs, log
fixtures grow trailing spaces.

## Behaviour

- `[global]` carries only the root flag.
- `[defaults]` applies two-space indentation, LF endings, and a final
  newline to every file type.
- Each `[[language]]` block overrides a single setting.
- Patterns default to `*.<name>` when `pattern` is absent.
- Markdown and `*.log` files keep their trailing whitespace.
- Log fixtures also keep their original final byte.

## Usage

    bash scripts/render.sh editorconfig.toml > .editorconfig
    bash scripts/validate.sh

`validate.sh` checks that every pattern in the TOML has a matching
section in the rendered file.

## Caveats

- No TOML library is used; the parser handles the flat subset in this
  repository and nothing else.
- Nested tables, inline arrays, and multi-line strings are rejected.
- Editor support for `.editorconfig` is assumed, not tested.

## Tests

    bash tests/run.sh

The suite runs `bash -n` over the scripts, renders the TOML, and asserts
the expected sections are present.
