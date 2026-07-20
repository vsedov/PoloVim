# PoloVim

PoloVim is a personal Neovim configuration managed as a Lua project with [Lux](https://lux.lumen-labs.org/) and a Neovim plugin layer with [rocks.nvim](https://github.com/lumen-oss/rocks.nvim).

## Lux

This repo has a `lux.toml`, so Lux commands should be run from this directory:

```sh
lx debug project
lx sync
lx check
lx fmt
lx lint
```

The Neovim startup code also loads Lux's Lua paths from a repo-local `.lux/5.1` tree when `lx` is installed.

## Plugins

`rocks.toml` remains the plugin manifest for rocks.nvim. Lux is used for Lua project tooling and package paths; rocks.nvim is still the practical Neovim plugin manager until its Lux-backed rewrite lands.
