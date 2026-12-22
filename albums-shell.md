---
title: The sqlite3 session
kernelspec:
  name: bash
  display_name: Bash
---

The `sqlite3` session for [](databases.md). It runs here, in a shell, and is shown on that page.

```{code-cell} bash
:tag: remove-cell
# The kernel reads ~/.bashrc. Use the book's sqlite3 and no personal settings.
unalias -a; unset -f sqlite3
export PATH="$PIXI_PROJECT_ROOT/.pixi/envs/default/bin:$PATH" HOME="$PIXI_PROJECT_ROOT/.jupyter"
cd "$PIXI_PROJECT_ROOT/data"
```

```{code-cell} bash
:label: sql-session
sqlite3 -readonly albums.db <<'EOF'
.mode column
.header on
.tables
.schema Track
.schema Album
.schema Artist
EOF
```
