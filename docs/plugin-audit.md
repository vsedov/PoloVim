# Plugin audit — rocks (199 plugins) → lazy-rebuild

Audited 2026-11-30 against live GitHub metadata. Old source: `PoloVim/rocks.toml`.
Pre-archive master = commit `8c58a19f`; old lazy modules = branch `origin/LazyMigration`.

## Kept (~60, current repos + port notes)

| area | plugins | port notes |
|---|---|---|
| manager | **lazy.nvim** (new) | stable branch |
| theme | kanagawa-paper (`thesimonho/kanagawa-paper`, branch `neovim`) | live in scaffold |
| treesitter | nvim-treesitter `branch=main`, rainbow-delimiters, hlargs, ts-node-action, treesj, indent-blankline v3.11 | main-branch rewrite: `require("nvim-treesitter").install{}`, `vim.treesitter.start()` autocmd; NO `configs.setup`; folds owned by ufo |
| completion | blink.cmp `version="1.*"` (v1.10.2), LuaSnip v2.\*, friendly-snippets, colorful-menu | `snippets.preset="luasnip"`; no blink.compat/lspkind (blink native) |
| LSP | nvim-lspconfig v2 (`vim.lsp.config/enable`), mason-org/mason.nvim + mason-lspconfig v2.3 (ensure_installed), fidget **v2 rewrite**, trouble v3, glance, actions-preview, inc-rename, conform.nvim (new: format door, `lsp_format="fallback"`) | servers: lua_ls, basedpyright, ruff, clangd, texlab, julials |
| picker | telescope v0.2.1 + plenary, **telescope-fzf-native** (replaces dormant zf-native), live-grep-args, zoxide (+zoxide.vim dep) | keymaps stay telescope |
| UI | heirline (port statusline+statuscolumn; dropbar owns winbar), dropbar **v14 (keys renamed)**, nvim-web-devicons, snacks.nvim (input/select/notifier/terminal; replaces archived dressing + nvim-notify) | |
| files | oil v2.16, yazi.nvim **v14 (opts renamed, needs yazi ≥26.8 — local 26.9.1 ✓)**, fileline, vim-eunuch, vim-suda, gx.nvim, direnv.vim | |
| move/edit | flash v2.1, nvim-spider, nvim-surround **v4 (re-check opts)**, nvim-autopairs, nvim-various-textobjs, vim-illuminate, guess-indent, neotab, better-escape, dial, text-case, yanky, nvim-hlslens, nvim-window-picker, grug-far 1.6.x, undotree, vim-maximizer, vim-repeat, harpoon `branch=harpoon2` | drop lasterisk/smart-splits? smart-splits **v3 breaking, repo moved** — keep |
| terminal | toggleterm (works on 0.12, slow upstream), edgy, kitty-scrollback **v9 (config rewritten)**, vim-kitty | |
| git | gitsigns **v2**, neogit v2, octo (picker=telescope) | |
| latex | vimtex v2.18, luasnip-latex-snippets | zero-config ftplugin |
| notes | neorg **v9.6.4** + deps {lua-utils.nvim, nvim-nio (hard dep), nui.nvim, pathlib.nvim} + **benlubas/neorg-interim-ls** (moved repo; completion via its engine — no blink engine in neorg yet), neorg-telescope, render-markdown **v8.14 (opts renamed)** | parser install path to verify (`:Neorg sync-parsers`) |
| python/other | nvim-conda (stale but conda workflow), requirements.txt.vim, python-import.nvim, img-clip, image.nvim v1.5 (needs `luarocks install magick` — not installed; spec guarded) | drop python.nvim/jqx |
| AI | **nickjvandyke/opencode.nvim** (replaces avante+copilot+wtf; snacks-backed) | OpenCode v2 integration, `<C-a>` ask / `<C-x>` select |
| notes | nvim-dirtytalk (spell), comment-box v1.0.2, vim-smartq v1.4.2, bufdelete? (archived — use `:bdelete`) | |

## Dropped, by reason

- **rocks-era artifacts**: rocks\*, lzn-auto-require, logging.nvim (repo 404), toml, luv (bundled), lux lockfiles
- **dead/archived**: none-ls(+extras/autoload), mason-null-ls, cmp_luasnip, dressing, modes.nvim, nvim-dd, exemplum (repo deleted), bufdelete, oil-image-preview, glow, hipairs, dmacro, expand, reach, bufonly, yanki, cool-substitute, neorg-se
- **duplicates (kept tool in bold)**: muren/ssr/rip-substitute → **grug-far**; smartyank/neoclip → **yanky**; bufexplorer/bufex/cybu/barbar+scope/bufonly → **vim-smartq + :bdelete**; arrow/mini.visits → **harpoon2**; compiler/compiler-explorer/officer/yeet/overseer-quick-tasks → **overseer v2**; iswap/sibling-swap → **treesj+ts-node-action**; quicker/bmessages/diaglist/troublesum/diagnostic-window/better-diagnostic-virtual-text → **trouble v3 + 0.11 native virtual_text**; vim-camelsnek → **text-case**; nvim-fundo → **undotree**; telescope-file-browser/sg/bookmarks/easypick/smart-open(+sqlite) → **oil/telescope/grug-far**; lspkind/blink.compat → **blink native**; multicursors (lean); refactoring.nvim (actions-preview+inc-rename cover); definition-or-references → **glance**; genghis → **oil+eunuch**; open-handlers → **gx.nvim**; vim-rooter → LSP root; lasterisk/accelerated-jk/edgemotion/exchange/stay-in-place/equal.operator/fold-cycle/winshift/scrollofffraction/stickybuf/garbage-day/capslock/vim-startuptime → dead or niche
- **AI replaced**: avante (moved org anyway), copilot.lua, wtf.nvim → **opencode.nvim**
- **parsers as plugins** (tree-sitter-\*): handled by nvim-treesitter main
- **user cut**: nvim-dap (with permission)

## Final trim — user-requested round 2 ("really want my setup cleaner")

Cuts on top of the table above (override any KEEP rows here; one-liners for easy re-add):

- **redundant with kept tooling**: hlargs (basedpyright semantic tokens), ts-node-action (treesj), glance (trouble + native gD), neotab (blink Tab), gx.nvim (0.12 native gx), vim-eunuch + vim-suda (oil; auto-mkdir already ported)
- **niche / barely used** (were `opt=true` or unmapped): nvim-window-picker, edgy, vim-maximizer, kitty-scrollback, comment-box, vim-kitty, telescope-zoxide + zoxide.vim (yazi covers), smart-splits (v3 port work for a kitty nicety; native ctrl-w remains)
- **stale / covered**: nvim-conda (direnv), requirements.txt.vim, image.nvim (magick rock missing; re-add after `luarocks install magick` if jukit image preview is wanted)

Final config: ~45 feature plugins + ~15 deps (from 199). Deps that stay: plenary, nui, pathlib, lua-utils, nvim-nio, promise-async, web-devicons, colorful-menu, friendly-snippets, zoxide—dropped.

## Open items
1. RESOLVED — norg parsers: built by `scripts/build-norg-parsers.sh` into `site/parser`.
2. RESOLVED — julials dropped from mason ensure + `automatic_enable.exclude`; julia runs via overseer templates when the binary appears.
3. RESOLVED — `vim.ui.select` served by `telescope-ui-select.nvim` (installed snacks has no standalone select module).
4. Pass-2 additions beyond the table above: nvim-treesitter-context, smear-cursor.nvim, telescope-ui-select.nvim, overleaf-autosync.nvim, vim-jukit, ltex_plus, snacks dashboard/zen/dim/scroll, native `vim._core.ui2` + cursor-line `virtual_lines` diagnostics, and pure-Lua utils (textobj/root/asyncmake).
5. Corrections to the table above (final state): vim-smartq NOT kept (buffer close is `<C-x>k` :bdelete); image.nvim NOT kept (magick rock missing — re-add only after `luarocks install magick`); diagnostics use `virtual_lines = { current_line = true }`, not virtual_text; project root via `lua/utils/root.lua` marker helper, not LSP root_dir.
6. Leftovers outside the repo: 56MB stale `~/.local/share/nvim/site/pack/core` (old vim.pack experiment — delete manually: `rm -rf ~/.local/share/nvim/site/pack/core`); nvim build is 2459 commits behind current 0.12-dev.
