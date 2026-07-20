# PoloVim

PoloVim is a highly customized and extensive Neovim configuration developed by [vsedov](https://github.com/vsedov). This configuration is designed for personal use and is constantly evolving.

## o_O Disclaimer

**IMPORTANT**: This config is for MY personal use. Don't expect it to work for you or anyone else. It's unstable, constantly changing, and I make no guarantees about its functionality for others.

## >_< Features

- One of the largest and most comprehensive Neovim configurations out there
- Uses [Lux](https://lux.lumen-labs.org/) for Lua project/package tooling
- Uses [rocks.nvim](https://github.com/lumen-oss/rocks.nvim) as the Neovim plugin manager
- Implements [rocks-lazy](https://github.com/lumen-oss/rocks-lazy.nvim) for lazy-loading
- Leverages [rocks bundles](https://github.com/nvim-neorocks/rocks.nvim#-bundles) for plugin management
- Incorporates everything available from the rocks.nvim ecosystem

## ¯\_(ツ)_/¯ Installation

Look, I'm not providing detailed instructions. If you really want to try:


## ^_^ Plugin Management

PoloVim uses:

- **Lux**: Lua project tooling through `lux.toml`, `lx sync`, `lx check`, `lx fmt`, and `lx lint`
- **rocks.nvim**: Core plugin manager
- **rocks-lazy**: For lazy-loading
- **rocks bundles**: Organizes plugins

Use Lua 5.1 for Lux commands so the project matches Neovim's LuaJIT runtime:

```sh
lx --lua-version 5.1 sync
```



## T_T License

MIT License. See [LICENSE](LICENSE) file.

## (╯°□°）╯︵ ┻━┻ Acknowledgements

- Neovim community
- rocks.nvim ecosystem developers

---

**Final Note**: This config is a constantly moving target. What works today might break tomorrow. Use at your own risk.


