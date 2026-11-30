-- Neorg 9.6 notes workspace.
-- NOTE: `:Neorg sync-parsers` calls the pre-main nvim-treesitter API, so the norg/norg_meta
-- parsers are built by `scripts/build-norg-parsers.sh` into stdpath("data")/site/parser;
-- queries ship with the neorg plugin itself.
return {
    {
        "nvim-neorg/neorg",
        version = "9.6.4",
        -- Neorg 9 must register workspaces/modules at startup; lazy loading it breaks commands.
        lazy = false,
        -- lazy plugins for the repos that exist on GitHub; the luarocks-only deps
        -- (moved off plugin paths by nvim-neorg) install via lazy's rocks support.
        dependencies = {
            "MunifTanjim/nui.nvim",
            "benlubas/neorg-interim-ls",
            { "nvim-neorg/neorg-telescope", dependencies = { "nvim-telescope/telescope.nvim" } },
        },
        rocks = { "lua-utils.nvim", "nvim-nio", "pathlib.nvim" },
        keys = {
            { "<leader>nt", "<cmd>Neorg mode traverse-heading<cr>", ft = "norg", desc = "Traverse headings" },
            { "<leader>nT", "<cmd>Neorg mode norg<cr>", ft = "norg", desc = "Norg mode" },
            {
                "<leader>nc",
                function()
                    vim.cmd("Neorg toc left")
                    vim.api.nvim_win_set_width(0, 27)
                    vim.cmd("wincmd p")
                end,
                ft = "norg",
                desc = "Table of contents",
            },
            { "<leader>nj", "<cmd>Neorg journal today<cr>", ft = "norg", desc = "Today's journal" },
            {
                "<leader>ns",
                "<cmd>Telescope neorg search_headings<cr>",
                ft = "norg",
                desc = "Search headings",
            },
            {
                "<leader>nf",
                "<cmd>Telescope neorg find_linkable<cr>",
                ft = "norg",
                desc = "Find linkable",
            },
        },
        config = function(_, opts)
            require("config.plugins.neorg").setup(opts)
        end,
    },
}
