-- Completion: blink.cmp (v1) with LuaSnip.
-- LSP capabilities are inherited on Neovim 0.11+, so nothing is wired by hand.
return {
    {
        src = "saghen/blink.cmp",
        version = vim.version.range("1.*"),
        event = { "InsertEnter", "CmdlineEnter" },
        dependencies = {
            "L3MON4D3/LuaSnip",
            "rafamadriz/friendly-snippets",
            "xzbdmw/colorful-menu.nvim",
        },
        opts = function()
            return require("config.plugins.blink").opts
        end,
    },
    {
        src = "L3MON4D3/LuaSnip",
        version = vim.version.range("v2.*"),
        -- Boot-critical off the startup path; blink's dependency resolution
        -- packadds it the moment InsertEnter loads blink.
        event = "VeryLazy",
        build = "make install_jsregexp",
        config = function(_, opts)
            require("config.plugins.luasnip").setup(opts)
        end,
    },
    { src = "rafamadriz/friendly-snippets" },
    { src = "xzbdmw/colorful-menu.nvim" },
}
