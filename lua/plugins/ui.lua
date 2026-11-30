-- Heirline statusline/statuscolumn (ported from the old config, winbar dropped:
-- dropbar owns the winbar) and dropbar.nvim for breadcrumbs.
return {
    {
        "rebelot/heirline.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        event = { "BufReadPost", "BufNewFile", "VeryLazy" },
        config = function(_, opts)
            require("config.plugins.heirline").setup(opts)
        end,
    },

    {
        "Bekaboo/dropbar.nvim",
        event = "VeryLazy",
        opts = {
            icons = { enable = true },
        },
    },

    {
        "nvim-treesitter/nvim-treesitter-context",
        event = "BufReadPost",
        -- Sticky function/section header at the top of the window; tracks the main branch.
        opts = { max_lines = 3, mode = "cursor", multiline_threshold = 1 },
    },

    {
        "sphamba/smear-cursor.nvim",
        event = "VeryLazy",
        opts = { stiffness = 0.6 },
    },
}
