-- Telescope: fuzzy finding and live grep.
return {
    {
        src = "nvim-telescope/telescope.nvim",
        version = vim.version.range("0.2.1"),
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-tree/nvim-web-devicons",
            "nvim-telescope/telescope-fzf-native.nvim",
            "nvim-telescope/telescope-live-grep-args.nvim",
            "nvim-telescope/telescope-ui-select.nvim",
        },
        cmd = "Telescope",
        keys = {
            { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find files" },
            { "<leader>fg", "<cmd>Telescope live_grep_args<cr>", desc = "Live grep (args)" },
            { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Buffers" },
            { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Help tags" },
            { "<leader>fk", "<cmd>Telescope keymaps<cr>", desc = "Keymaps" },
            { "<leader>fc", "<cmd>Telescope commands<cr>", desc = "Commands" },
            { "<leader>fo", "<cmd>Telescope oldfiles<cr>", desc = "Old files" },
            { "<leader>fw", "<cmd>Telescope grep_string<cr>", desc = "Grep word under cursor" },
        },
        opts = function()
            return require("config.plugins.telescope").opts
        end,
        config = function(_, opts)
            require("config.plugins.telescope").setup(opts)
        end,
    },

    -- Dependencies: separate top-level specs so vim.pack installs them.
    { src = "nvim-lua/plenary.nvim" },
    { src = "nvim-tree/nvim-web-devicons" },
    {
        src = "nvim-telescope/telescope-fzf-native.nvim",
        build = "make",
    },
    { src = "nvim-telescope/telescope-live-grep-args.nvim" },
    { src = "nvim-telescope/telescope-ui-select.nvim" },
}
