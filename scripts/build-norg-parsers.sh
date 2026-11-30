#!/usr/bin/env bash
# Build the norg/norg_meta parsers that nvim-treesitter main cannot install
# (neorg's :Neorg sync-parsers targets the pre-main treesitter API).
# parser.c must compile as C and scanner.cc as C++, then link — a single
# C++ invocation chokes on the generated parser's designator order.
# Output goes to stdpath("data")/site/parser, which nvim searches by default.
# Queries ship with the neorg plugin itself. Re-run after a neorg major bump.
set -euo pipefail

DEST="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/site/parser"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

build_one() {
    local repo="$1" name="$2"
    echo "building $name ..."
    git clone --quiet --depth 1 "https://github.com/nvim-neorg/$repo" "$TMP/$name"
    (
        cd "$TMP/$name"
        cc -O2 -fPIC -I src -c src/parser.c -o parser.o
        local objs="parser.o"
        if [ -f src/scanner.cc ]; then
            g++ -O2 -fPIC -I src -c src/scanner.cc -o scanner.o
            objs="$objs scanner.o"
        elif [ -f src/scanner.c ]; then
            cc -O2 -fPIC -I src -c src/scanner.c -o scanner.o
            objs="$objs scanner.o"
        fi
        g++ -O2 -fPIC -shared $objs -o "$name.so"
    )
    mkdir -p "$DEST"
    mv "$TMP/$name/$name.so" "$DEST/$name.so"
    echo "built $DEST/$name.so"
}

build_one tree-sitter-norg norg
build_one tree-sitter-norg-meta norg_meta
