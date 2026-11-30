-- snacks.nvim: only the decoration-free utilities this config needs.
-- Replaces archived dressing.nvim and nvim-notify. Telescope stays the picker,
-- heirline owns the statuscolumn and oil/yazi own the filesystem.
return {
    {
        "folke/snacks.nvim",
        priority = 1000,
        lazy = false,
        opts = function()
            return require("config.plugins.snacks").opts
        end,
    },
}
