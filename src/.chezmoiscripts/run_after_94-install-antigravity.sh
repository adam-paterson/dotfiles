#!/bin/sh
set -eu
# Antigravity CLI (agy) isn't packaged for mise. Its installer puts a
# self-updating binary in ~/.local/bin, so only install when missing.
[ -x "$HOME/.local/bin/agy" ] && exit 0
curl -fsSL https://antigravity.google/cli/install.sh | bash
