-- LaTeX: vimtex zero-config ftplugin plus the user's old compiler/view settings.
return {
    {
        "lervag/vimtex",
        ft = "tex",
        init = function()
            require("config.plugins.vimtex").init()
        end,
        config = function(_, opts)
            require("config.plugins.vimtex").setup(opts)
        end,
        keys = {
            { "<leader>lc", "<cmd>VimtexCompile<cr>", ft = "tex", desc = "Compile" },
            { "<leader>lv", "<cmd>VimtexView<cr>", ft = "tex", desc = "View PDF" },
            { "<leader>lt", "<cmd>VimtexTocToggle<cr>", ft = "tex", desc = "Table of contents" },
        },
    },
    {
        "iurimateus/luasnip-latex-snippets.nvim",
        ft = "tex",
        dependencies = { "L3MON4D3/LuaSnip", "lervag/vimtex" },
        -- Math autosnippets only fire when LuaSnip runs with enable_autosnippets = true.
        config = function()
            require("luasnip-latex-snippets").setup()
        end,
    },
    {
        -- Markdown rendering for markdown and norg buffers. Kept here (not python/neorg) so it has one owner.
        "MeanderingProgrammer/render-markdown.nvim",
        ft = { "markdown", "norg" },
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        opts = {},
    },

    {
        "joongwon/overleaf-autosync.nvim",
        ft = "tex",
        -- Git-bridge to an Overleaf project (git clone https://git.overleaf.com/<id>):
        -- debounced commit + pull --rebase + push; blocks on conflict, never force.
        -- shortcut: use a DEDICATED clone — the whitelist filters sync, not your commits,
        -- and autosync is no backup.
        opts = { whitelist_file = ".overleafwl", auto_push = true, debounce_ms = 1500 },
    },
}
