-- Movement, text objects and small editor utilities.
return {
    {
        "folke/flash.nvim",
        event = "VeryLazy",
        keys = {
            {
                "s",
                mode = { "n", "x", "o" },
                function()
                    require("flash").jump()
                end,
                desc = "Flash",
            },
            {
                "S",
                mode = { "n", "x", "o" },
                function()
                    require("flash").treesitter()
                end,
                desc = "Flash treesitter",
            },
            -- Load triggers only; f/F/t/T keep their native behaviour.
            "f",
            "F",
            "t",
            "T",
        },
        opts = function()
            return require("config.plugins.flash").opts
        end,
    },

    {
        "chrisgrieser/nvim-spider",
        event = "VeryLazy",
        opts = function()
            return require("config.plugins.spider").opts
        end,
        config = function(_, opts)
            require("config.plugins.spider").setup(opts)
        end,
    },

    {
        "kylechui/nvim-surround",
        version = "4.*",
        event = "VeryLazy",
        -- v4 dropped keymaps from setup(): its defaults already match the old
        -- ys/yss/yS/ySS/ds/cs chords, only the visual surround needs remapping.
        keys = {
            { "gs", "<Plug>(nvim-surround-visual)", mode = "x", desc = "Surround selection" },
        },
        opts = {},
    },

    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        opts = function()
            return require("config.plugins.autopairs").opts
        end,
    },

    {
        "chrisgrieser/nvim-various-textobjs",
        event = "VeryLazy",
        opts = {
            useDefaultKeymaps = true,
            -- gc stays native (comment operator); gx keeps 0.12-native URL opening.
            disabledKeymaps = { "gc" },
        },
        keys = {
            {
                "aS",
                function()
                    require("various-textobjs").subword(false)
                end,
                mode = { "o", "x" },
                desc = "Outer subword",
            },
            {
                "iS",
                function()
                    require("various-textobjs").subword(true)
                end,
                mode = { "o", "x" },
                desc = "Inner subword",
            },
            {
                "ii",
                function()
                    local textobjs = require("various-textobjs")
                    if vim.fn.indent(".") == 0 then
                        textobjs.entireBuffer()
                    else
                        textobjs.indentation("inner", "inner")
                    end
                end,
                mode = { "o", "x" },
                desc = "Inner indentation",
            },
        },
    },

    {
        "RRethy/vim-illuminate",
        event = { "BufReadPost", "BufNewFile" },
        config = function(_, opts)
            require("config.plugins.illuminate").setup(opts)
        end,
    },

    {
        "NMAC427/guess-indent.nvim",
        event = { "BufReadPost", "BufNewFile" },
        opts = {
            auto_cmd = true,
            filetype_exclude = { "netrw", "neo-tree", "tutor" },
            buftype_exclude = { "help", "nofile", "terminal", "prompt" },
        },
    },

    {
        "max397574/better-escape.nvim",
        event = "InsertEnter",
        opts = function()
            return require("config.plugins.better-escape").opts
        end,
    },

    {
        "monaqa/dial.nvim",
        event = "VeryLazy",
        config = function(_, opts)
            require("config.plugins.dial").setup(opts)
        end,
    },

    {
        "johmsalas/text-case.nvim",
        dependencies = { "nvim-telescope/telescope.nvim" },
        event = "VeryLazy",
        config = function()
            require("textcase").setup({})
            require("telescope").load_extension("textcase")
        end,
    },

    {
        "gbprod/yanky.nvim",
        dependencies = { "kkharji/sqlite.lua" },
        event = { "BufReadPost", "BufNewFile" },
        opts = function()
            return require("config.plugins.yanky").opts
        end,
        keys = {
            { "y", "<Plug>(YankyYank)", mode = { "n", "x" }, desc = "Yank" },
            -- Normal mode only: the core config owns visual-mode paste.
            { "p", "<Plug>(YankyPutAfter)", desc = "Put" },
            { "P", "<Plug>(YankyPutBefore)", desc = "Put before" },
            { "gp", "<Plug>(YankyGPutAfter)", desc = "Put and select" },
            { "gP", "<Plug>(YankyGPutBefore)", desc = "Put before and select" },
            { "]p", "<Plug>(YankyCycleForward)", desc = "Next yank" },
            { "[p", "<Plug>(YankyCycleBackward)", desc = "Previous yank" },
        },
    },

    {
        "kevinhwang91/nvim-hlslens",
        event = "VeryLazy",
        config = function(_, opts)
            require("config.plugins.hlslens").setup(opts)
        end,
    },

    {
        "MagicDuck/grug-far.nvim",
        cmd = "GrugFar",
        keys = {
            {
                "<leader>sr",
                function()
                    require("grug-far").open()
                end,
                desc = "Search and replace",
            },
        },
        opts = {},
    },

    {
        "mbbill/undotree",
        cmd = { "UndotreeToggle", "UndotreeShow", "UndotreeHide", "UndotreeFocus" },
        keys = {
            { "<leader>ut", "<cmd>UndotreeToggle<cr>", desc = "Undo tree" },
        },
    },

    {
        "tpope/vim-repeat",
        event = "VeryLazy",
    },

    {
        "lewis6991/fileline.nvim",
        event = "VeryLazy",
    },

    {
        "psliwka/vim-dirtytalk",
        event = "VeryLazy",
        init = function()
            vim.opt.spelllang:append("programming")
        end,
    },
}
