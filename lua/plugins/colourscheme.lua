-- Light/dark kanagawa-paper follows vim.o.background.
-- `name` is the pack directory, and must match the colorscheme option passed to
-- config.pack.setup() so the engine applies it after loading this plugin.
return {
    {
        src = "sho-87/kanagawa-paper.nvim",
        name = "kanagawa-paper",
        -- The repo moved to thesimonho/kanagawa-paper; the neovim branch is the
        -- installable runtime (main is development source that needs a build).
        version = "neovim",
        priority = 1000,
        opts = function()
            return require("config.plugins.kanagawa-paper").opts
        end,
        config = function(_, opts)
            require("config.plugins.kanagawa-paper").setup(opts)
        end,
    },
}
