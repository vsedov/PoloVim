-- Statusline (lualine), statuscolumn (native) and dropbar.nvim for breadcrumbs.
return {
    {
        src = "nvim-lualine/lualine.nvim",
        event = { "BufReadPost", "VeryLazy" },
        config = function()
            require("config.plugins.lualine").setup()
            require("config.statuscolumn").setup()
        end,
    },

    {
        src = "Bekaboo/dropbar.nvim",
        event = "VeryLazy",
        opts = {
            icons = { enable = true },
        },
    },

    {
        src = "nvim-treesitter/nvim-treesitter-context",
        event = "BufReadPost",
        -- Sticky function/section header at the top of the window; tracks the main branch.
        opts = { max_lines = 3, mode = "cursor", multiline_threshold = 1 },
        -- module is "treesitter-context"; the repo name is not the module.
        config = function(_, opts)
            require("treesitter-context").setup(opts)
        end,
    },

    {
        src = "sphamba/smear-cursor.nvim",
        event = "VeryLazy",
        opts = { stiffness = 0.6 },
        -- module is "smear_cursor"; the repo name is not the module.
        config = function(_, opts)
            require("smear_cursor").setup(opts)
        end,
    },
}
