-- Treesitter, folding and syntax-aware editing helpers.
return {
    {
        src = "nvim-treesitter/nvim-treesitter",
        version = "main",
        -- Builds run before the plugin is on 'runtimepath', so :TSUpdate would
        -- not exist yet; packadd it first (updates installed parsers only).
        build = function()
            vim.cmd.packadd("nvim-treesitter")
            vim.cmd("TSUpdate")
        end,
        config = function(_, opts)
            require("config.plugins.treesitter").setup(opts)
        end,
    },

    -- Folds are owned by nvim-ufo; options are set here so options.lua stays untouched.
    {
        src = "kevinhwang91/nvim-ufo",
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

    { src = "kevinhwang91/promise-async" },

    {
        src = "HiPhish/rainbow-delimiters.nvim",
        event = "VeryLazy",
        config = function(_, opts)
            require("config.plugins.rainbow-delimiters").setup(opts)
        end,
    },

    {
        src = "Wansmer/treesj",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        keys = {
            -- normal-mode gs; nvim-surround owns visual-mode gs.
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
        src = "lukas-reineke/indent-blankline.nvim",
        version = vim.version.range("3.*"),
        event = { "BufReadPost", "BufNewFile" },
        opts = function()
            return require("config.plugins.indent-blankline").opts
        end,
        -- The module is "ibl", not the repo name.
        config = function(_, opts)
            require("ibl").setup(opts)
        end,
    },
}
