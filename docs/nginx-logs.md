# Log fixture whitespace

Access logs are append-only and are usually copied into fixtures for
parser tests. Two editor defaults fight that workflow.

## Trailing whitespace

`trim_trailing_whitespace = true` rewrites a fixture on save and can
change the byte length a parser test asserts on. The `*.log` block
therefore disables trimming.

## Final newline

`insert_final_newline = true` appends a byte that nginx never writes.
The `*.log` block sets `insert_final_newline = false` so a fixture keeps
its original shape.

## Indentation

Log lines never start with whitespace, so `indent_size` from `[*]`
applies but is never exercised. The override exists for editors that
reindent on paste.

## Regenerating

    bash scripts/render.sh editorconfig.toml > .editorconfig
