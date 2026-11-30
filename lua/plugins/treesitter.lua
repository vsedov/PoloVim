-- Treesitter, folding and syntax-aware editing helpers.
return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        config = function(_, opts)
            require("config.plugins.treesitter").setup(opts)
        end,
    },

    -- Folds are owned by nvim-ufo; options are set here so options.lua stays untouched.
    {
        "kevinhwang91/nvim-ufo",
        dependencies = { "kevinhwang91/promise-async" },
        event = { "BufReadPost", "BufNewFile" },
        keys = {
            {
                "zR",
                function()
                    require("ufo").openAllFolds()
                end,
                desc = "Open all folds",
            },
            {
                "zM",
                function()
                    require("ufo").closeAllFolds()
                end,
                desc = "Close all folds",
            },
            {
                "zP",
                function()
                    require("ufo").peekFoldedLinesUnderCursor()
                end,
                desc = "Peek fold",
            },
        },
        config = function(_, opts)
            require("config.plugins.ufo").setup(opts)
        end,
    },

    {
        "HiPhish/rainbow-delimiters.nvim",
        event = "VeryLazy",
        config = function(_, opts)
            require("config.plugins.rainbow-delimiters").setup(opts)
        end,
    },

    {
        "Wansmer/treesj",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        keys = {
            {
                "gs",
                function()
                    require("treesj").toggle()
                end,
                desc = "Toggle split/join",
            },
        },
        opts = {
            use_default_keymaps = false,
            max_join_length = 120,
        },
    },

    {
        "lukas-reineke/indent-blankline.nvim",
        version = "3.*",
        event = { "BufReadPost", "BufNewFile" },
        main = "ibl",
        opts = function()
            return require("config.plugins.indent-blankline").opts
        end,
    },
}
