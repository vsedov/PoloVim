return {
    {
        src = "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        opts = function()
            return require("config.plugins.gitsigns").opts
        end,
        keys = {
            {
                "<leader>ghs",
                function()
                    require("gitsigns").stage_hunk()
                end,
                desc = "Stage hunk",
            },
            {
                "<leader>ghr",
                function()
                    require("gitsigns").reset_hunk()
                end,
                desc = "Reset hunk",
            },
            {
                "<leader>ghu",
                function()
                    require("gitsigns").undo_stage_hunk()
                end,
                desc = "Undo stage hunk",
            },
            {
                "<leader>ghp",
                function()
                    require("gitsigns").preview_hunk()
                end,
                desc = "Preview hunk",
            },
            {
                "<leader>ghb",
                function()
                    require("gitsigns").blame_line()
                end,
                desc = "Blame line",
            },
            {
                "<leader>ghj",
                function()
                    require("gitsigns").next_hunk()
                end,
                desc = "Next hunk",
            },
            {
                "<leader>ghk",
                function()
                    require("gitsigns").prev_hunk()
                end,
                desc = "Previous hunk",
            },
            {
                "<leader>ghd",
                function()
                    require("gitsigns").diffthis()
                end,
                desc = "Diff this",
            },
            {
                "<leader>ght",
                function()
                    require("gitsigns").toggle_deleted()
                end,
                desc = "Toggle deleted",
            },
            {
                "<leader>gtb",
                function()
                    require("gitsigns").toggle_current_line_blame()
                end,
                desc = "Toggle line blame",
            },
        },
    },
    {
        src = "NeogitOrg/neogit",
        cmd = "Neogit",
        dependencies = { "nvim-lua/plenary.nvim", "nvim-telescope/telescope.nvim" },
        keys = {
            { "<leader>gg", "<cmd>Neogit<cr>", desc = "Neogit" },
            { "<leader>gc", "<cmd>Neogit commit<cr>", desc = "Commit" },
            { "<leader>gl", "<cmd>Neogit log<cr>", desc = "Log" },
            { "<leader>gp", "<cmd>Neogit pull<cr>", desc = "Pull" },
            { "<leader>gP", "<cmd>Neogit push<cr>", desc = "Push" },
        },
        opts = function()
            return require("config.plugins.neogit").opts
        end,
    },
    {
        src = "pwntester/octo.nvim",
        cmd = "Octo",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-telescope/telescope.nvim",
            "nvim-tree/nvim-web-devicons",
        },
        keys = { { "<leader>go", "<cmd>Octo<cr>", desc = "Octo (GitHub)" } },
        opts = { picker = "telescope" },
    },
    {
        -- Magit-style jj UI. It registers no user command (README: "There are no
        -- user commands"), so a key is the only lazy trigger; require("jujutsu").open()
        -- is the README's quickstart entry point and opts = {} runs jj.setup().
        src = "dont-be-evil-company/jujutsu.nvim",
        keys = {
            {
                "<leader>gj",
                function()
                    require("jujutsu").open()
                end,
                desc = "Jujutsu (Magit-style)",
            },
        },
        opts = {},
    },
}
