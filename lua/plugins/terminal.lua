-- Terminal: toggleterm for shell/lazygit floats and kitty scrollback browsing.
-- edgy.nvim was not meaningfully configured in the old config, so it is not added.
return {
    {
        "akinsho/toggleterm.nvim",
        version = "2.*",
        cmd = { "ToggleTerm", "TermExec", "ToggleTermToggleAll" },
        keys = {
            { "<leader>tt", "<cmd>ToggleTerm<cr>", desc = "Toggle terminal" },
            {
                "<leader>tg",
                function()
                    require("toggleterm.terminal").Terminal:new({
                        cmd = "lazygit",
                        hidden = true,
                        direction = "float",
                    }):toggle()
                end,
                desc = "Lazygit",
            },
        },
        config = function(_, opts)
            require("config.plugins.toggleterm").setup(opts)
        end,
    },
}
