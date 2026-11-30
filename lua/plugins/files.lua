-- Filesystem: oil for quick buffer-style edits, yazi for browsing.
return {
    {
        "stevearc/oil.nvim",
        version = "2.*",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        keys = {
            { "-", "<cmd>Oil --float<cr>", desc = "Oil (float)" },
        },
        opts = function()
            return require("config.plugins.oil").opts
        end,
    },

    {
        "mikavilpas/yazi.nvim",
        version = "14.*",
        dependencies = { "nvim-lua/plenary.nvim" },
        keys = {
            { "<leader>fy", "<cmd>Yazi<cr>", desc = "Yazi (current file)" },
            { "<leader>fY", "<cmd>Yazi cwd<cr>", desc = "Yazi (cwd)" },
        },
        opts = {
            -- Oil owns directory opens; yazi is opt-in via <leader>fy.
            open_for_directories = false,
        },
    },
}
