-- LaTeX: vimtex zero-config ftplugin plus the user's old compiler/view settings.
return {
    {
        src = "lervag/vimtex",
        -- The engine's FileType trigger runs after nvim sourced ftplugin/ files,
        -- so vimtex's per-buffer commands would never be defined for the first
        -- tex buffer. Buffer patterns load it before filetype detection.
        event = { "BufReadPre *.tex", "BufNewFile *.tex" },
        init = function()
            require("config.plugins.vimtex").init()
            -- The engine has no per-key `ft`; keep the maps buffer-local to tex.
            vim.api.nvim_create_autocmd("FileType", {
                pattern = "tex",
                callback = function(ev)
                    local function map(lhs, rhs, desc)
                        vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
                    end
                    map("<leader>lc", "<cmd>VimtexCompile<cr>", "Compile")
                    map("<leader>lv", "<cmd>VimtexView<cr>", "View PDF")
                    map("<leader>lt", "<cmd>VimtexTocToggle<cr>", "Table of contents")
                end,
            })
        end,
        config = function(_, opts)
            require("config.plugins.vimtex").setup(opts)
        end,
    },
    {
        src = "iurimateus/luasnip-latex-snippets.nvim",
        ft = "tex",
        dependencies = { "L3MON4D3/LuaSnip", "lervag/vimtex" },
        -- Math autosnippets only fire when LuaSnip runs with enable_autosnippets = true.
        config = function()
            require("luasnip-latex-snippets").setup()
        end,
    },
    {
        -- Markdown rendering for markdown and norg buffers. Kept here (not python/neorg) so it has one owner.
        src = "MeanderingProgrammer/render-markdown.nvim",
        ft = { "markdown", "norg" },
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        opts = {},
    },

    {
        src = "joongwon/overleaf-autosync.nvim",
        ft = "tex",
        -- Git-bridge to an Overleaf project (git clone https://git.overleaf.com/<id>):
        -- debounced commit + pull --rebase + push; blocks on conflict, never force.
        -- shortcut: use a DEDICATED clone — the whitelist filters sync, not your commits,
        -- and autosync is no backup.
        opts = { whitelist_file = ".overleafwl", auto_push = true, debounce_ms = 1500 },
        -- module is "overleaf_autosync"; the repo name is not the module.
        config = function(_, opts)
            require("overleaf_autosync").setup(opts)
        end,
    },
}
