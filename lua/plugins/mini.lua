-- mini.nvim: mini.clue (which-key replacement; user-confirmed).
-- The monorepo lazy-loads its modules on require, one spec covers it.
return {
    {
        src = "nvim-mini/mini.nvim",
        event = "VeryLazy",
        config = function()
            require("config.plugins.mini-clue").setup()
        end,
    },
}
