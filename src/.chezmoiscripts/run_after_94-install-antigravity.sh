#!/bin/sh
set -eu
# Antigravity CLI (agy) isn't packaged for mise. Its installer puts a
# self-updating binary in ~/.local/bin, so only install when missing.
[ -x "$HOME/.local/bin/agy" ] && exit 0
# Fish config already puts ~/.local/bin on PATH; stop the installer editing
# shell profiles that chezmoi manages.
# ponytail: sed on upstream script; if the line changes, the PATH edit returns
# and shows up as chezmoi drift.
curl -fsSL https://antigravity.google/cli/install.sh |
    sed 's/"$BINARY_PATH" install/"$BINARY_PATH" install --skip-path/' | bash
