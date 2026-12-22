-- Alpha start screen (replaces snacks.dashboard): shown only when nvim is
-- started without file arguments.
return {
    {
        src = "https://github.com/goolord/alpha-nvim",
        config = function()
            require("config.plugins.alpha").setup()
        end,
    },
}
