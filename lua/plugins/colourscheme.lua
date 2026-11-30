-- Light/dark kanagawa-paper follows vim.o.background.
return {
    {
        "sho-87/kanagawa-paper.nvim",
        -- The repo moved to thesimonho/kanagawa-paper; the neovim branch is the
        -- installable runtime (main is development source that needs a build).
        branch = "neovim",
        lazy = false,
        priority = 1000,
        opts = function()
            return require("config.plugins.kanagawa-paper").opts
        end,
        config = function(_, opts)
            require("config.plugins.kanagawa-paper").setup(opts)
        end,
    },
}
