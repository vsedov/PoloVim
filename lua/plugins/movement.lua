-- Movement, text objects and small editor utilities.
return {
    {
        -- The GitHub repo is a tombstone ("nuke it from orbit" removed lua/);
        -- the maintained source is the Codeberg repo the README points to.
        -- leap has no first-class setup(): configuration is assignable via
        -- require("leap").opts, and the zero-config defaults are used here.
        src = "https://codeberg.org/andyg/leap.nvim",
        keys = {
            {
                "s",
                -- leap's API is leap.leap(), not .jump() (the amendment's rhs);
                -- this matches the <Plug>(leap) definition.
                function()
                    require("leap").leap({ windows = { vim.fn.win_getid() }, inclusive = true })
                end,
                mode = { "n", "x", "o" },
                desc = "Leap",
            },
            {
                "S",
                function()
                    require("leap.treesitter").select()
                end,
                mode = { "n", "x", "o" },
                desc = "Leap treesitter (select)",
            },
        },
    },

    {
        src = "chrisgrieser/nvim-spider",
        event = "VeryLazy",
        opts = function()
            return require("config.plugins.spider").opts
        end,
        config = function(_, opts)
            require("config.plugins.spider").setup(opts)
        end,
    },

    {
        src = "kylechui/nvim-surround",
        version = vim.version.range("4.*"),
        event = "VeryLazy",
        -- v4 dropped keymaps from setup(): its defaults already match the old
        -- ys/yss/yS/ySS/ds/cs chords, only the visual surround needs remapping.
        keys = {
            { "gs", "<Plug>(nvim-surround-visual)", mode = "x", desc = "Surround selection" },
        },
        opts = {},
    },

    {
        src = "windwp/nvim-autopairs",
        event = "InsertEnter",
        opts = function()
            return require("config.plugins.autopairs").opts
        end,
    },

    {
        src = "chrisgrieser/nvim-various-textobjs",
        event = "VeryLazy",
        opts = {
            useDefaultKeymaps = true,
            -- gc stays native (comment operator); gx keeps 0.12-native URL opening.
            disabledKeymaps = { "gc" },
        },
        -- Module name ("various-textobjs") differs from the repo name, so setup
        -- is explicit instead of the engine's module inference.
        config = function(_, opts)
            require("various-textobjs").setup(opts)
        end,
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
        src = "RRethy/vim-illuminate",
        event = { "BufReadPost", "BufNewFile" },
        config = function(_, opts)
            require("config.plugins.illuminate").setup(opts)
        end,
    },

    {
        src = "NMAC427/guess-indent.nvim",
        event = { "BufReadPost", "BufNewFile" },
        opts = {
            auto_cmd = true,
            filetype_exclude = { "netrw", "neo-tree", "tutor" },
            buftype_exclude = { "help", "nofile", "terminal", "prompt" },
        },
    },

    {
        src = "max397574/better-escape.nvim",
        event = "InsertEnter",
        opts = function()
            return require("config.plugins.better-escape").opts
        end,
        -- module is "better_escape"; the repo name is not the module.
        config = function(_, opts)
            require("better_escape").setup(opts)
        end,
    },

    {
        src = "monaqa/dial.nvim",
        event = "VeryLazy",
        config = function(_, opts)
            require("config.plugins.dial").setup(opts)
        end,
    },

    {
        src = "gbprod/yanky.nvim",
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

    -- yanky's sqlite persistence backend (module "sqlite"); installed here because
    -- the engine installs only top-level specs.
    { src = "kkharji/sqlite.lua" },

    {
        src = "kevinhwang91/nvim-hlslens",
        event = "VeryLazy",
        config = function(_, opts)
            require("config.plugins.hlslens").setup(opts)
        end,
    },

    {
        src = "MagicDuck/grug-far.nvim",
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
        src = "mbbill/undotree",
        cmd = { "UndotreeToggle", "UndotreeShow", "UndotreeHide", "UndotreeFocus" },
        keys = {
            { "<leader>ut", "<cmd>UndotreeToggle<cr>", desc = "Undo tree" },
        },
    },

    {
        src = "tpope/vim-repeat",
        event = "VeryLazy",
    },

    {
        src = "psliwka/vim-dirtytalk",
        -- Immediate: its spell/ dir must be on rtp before any buffer turns
        -- spell on, else vim prompts to download a missing word list mid-
        -- command (which breaks neorg's journal ":e file | w").
        init = function()
            vim.opt.spelllang:append("programming")
        end,
    },
}
