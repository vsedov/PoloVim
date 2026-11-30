-- which-key: leader groups and a buffer-local keymap help.
return {
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = function()
            return require("config.plugins.which-key").opts
        end,
    },
}
