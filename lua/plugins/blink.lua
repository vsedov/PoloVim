-- Completion: blink.cmp (v1) with LuaSnip.
-- LSP capabilities are inherited on Neovim 0.11+, so nothing is wired by hand.
return {
    {
        "saghen/blink.cmp",
        version = "1.*",
        event = { "InsertEnter", "CmdlineEnter" },
        dependencies = {
            {
                "L3MON4D3/LuaSnip",
                version = "v2.*",
                build = "make install_jsregexp",
                config = function(_, opts)
                    require("config.plugins.luasnip").setup(opts)
                end,
            },
            "rafamadriz/friendly-snippets",
            "xzbdmw/colorful-menu.nvim",
        },
        opts = function()
            return require("config.plugins.blink").opts
        end,
    },
}
