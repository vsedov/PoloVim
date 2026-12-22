-- Filesystem: oil for quick buffer-style edits, yazi for browsing.
return {
    {
        src = "stevearc/oil.nvim",
        version = vim.version.range("2.*"),
        dependencies = { "nvim-tree/nvim-web-devicons" },
        keys = {
            { "-", "<cmd>Oil --float<cr>", desc = "Oil (float)" },
        },
        opts = function()
            return require("config.plugins.oil").opts
        end,
    },

    {
        src = "mikavilpas/yazi.nvim",
        version = vim.version.range("14.*"),
        dependencies = { "nvim-lua/plenary.nvim" },
        keys = {
            { "<leader>fy", "<cmd>Yazi<cr>", desc = "Yazi (current file)" },
            { "<leader>fY", "<cmd>Yazi cwd<cr>", desc = "Yazi (cwd)" },
            { "<leader>fr", "<cmd>Yazi toggle<cr>", desc = "Yazi (resume last session)" },
        },
        opts = {
            -- Oil owns directory opens; yazi is opt-in via <leader>fy.
            open_for_directories = false,
            enable_mouse_support = true,
            floating_window_scaling_factor = 0.92,
            -- Inside yazi: <c-s> grep dir (telescope), <c-g> replace (grug-far),
            -- <c-q> quickfix, <tab> cycle open buffers, <f1> help.
        },
    },
}
