-- Neorg 9.6 notes workspace.
-- NOTE: `:Neorg sync-parsers` calls the pre-main nvim-treesitter API, so the norg/norg_meta
-- parsers are built by `scripts/build-norg-parsers.sh` into stdpath("data")/site/parser;
-- queries ship with the neorg plugin itself.
return {
    {
        src = "nvim-neorg/neorg",
        version = vim.version.range("9.6.4"),
        -- Neorg 9 must register workspaces/modules at startup; lazy loading it
        -- breaks commands. The engine treats any spec with keys/cmd/ft/event as
        -- lazy, so the norg mappings are buffer-local FileType maps instead of
        -- a `keys` list (which would defer startup).
        init = function()
            vim.api.nvim_create_autocmd("FileType", {
                pattern = "norg",
                callback = function(ev)
                    local function map(lhs, rhs, desc)
                        vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
                    end
                    map("<leader>nt", "<cmd>Neorg mode traverse-heading<cr>", "Traverse headings")
                    map("<leader>nT", "<cmd>Neorg mode norg<cr>", "Norg mode")
                    map("<leader>nc", function()
                        vim.cmd("Neorg toc left")
                        vim.api.nvim_win_set_width(0, 27)
                        vim.cmd("wincmd p")
                    end, "Table of contents")
                    map("<leader>nj", "<cmd>Neorg journal today<cr>", "Today's journal")
                    map("<leader>ns", "<cmd>Telescope neorg search_headings<cr>", "Search headings")
                    map("<leader>nf", "<cmd>Telescope neorg find_linkable<cr>", "Find linkable")
                end,
            })
        end,
        dependencies = {
            "MunifTanjim/nui.nvim",
            "benlubas/neorg-interim-ls",
            -- neorg's setup requires the bridge on rtp at boot: the bridge
            -- implements neorg.modules.core.integrations.telescope.module.
            -- Telescope therefore loads with it — deliberate, ~3ms.
            "nvim-neorg/neorg-telescope",
            "nvim-neorg/lua-utils.nvim",
            "nvim-neotest/nvim-nio",
            "pysan3/pathlib.nvim",
        },
        config = function(_, opts)
            require("config.plugins.neorg").setup(opts)
        end,
    },

    -- Dependencies (the old spec installed the luarocks-only ones via lazy rocks).
    { src = "MunifTanjim/nui.nvim" },
    { src = "benlubas/neorg-interim-ls" },
    {
        -- Post-startup so the telescope bridge stops dragging telescope and
        -- its extensions onto the boot path; neorg pickers still work, the
        -- engine dependency-loads telescope on first use.
        src = "nvim-neorg/neorg-telescope",
        event = "VeryLazy",
        dependencies = { "nvim-telescope/telescope.nvim" },
    },
    { src = "nvim-neorg/lua-utils.nvim" },
    { src = "nvim-neotest/nvim-nio" },
    { src = "pysan3/pathlib.nvim" },
}
