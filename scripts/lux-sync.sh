#!/usr/bin/env sh
set -eu

cd "${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
exec lx --no-progress --lua-version 5.1 sync "$@"
