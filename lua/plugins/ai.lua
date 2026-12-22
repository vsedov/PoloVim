-- AI: opencode.nvim replaces the previous avante/copilot setup.
return {
    {
        src = "nickjvandyke/opencode.nvim",
        keys = {
            {
                "<C-a>",
                function()
                    require("opencode").ask("@this: ")
                end,
                mode = { "n", "x" },
                desc = "Ask OpenCode",
            },
            {
                "<C-x>",
                function()
                    require("opencode").select()
                end,
                mode = { "n", "x" },
                desc = "Select OpenCode action",
            },
            {
                "<leader>oa",
                function()
                    require("opencode").ask("@this: ")
                end,
                desc = "Ask OpenCode",
            },
            {
                "<leader>oo",
                function()
                    require("opencode").select()
                end,
                desc = "Select OpenCode action",
            },
            {
                "<leader>os",
                function()
                    require("opencode.server.discovery")
                        .get()
                        :next(function()
                            vim.notify("opencode: server ready")
                        end)
                        :catch(function(err)
                            vim.notify("opencode: " .. tostring(err), vim.log.levels.ERROR)
                        end)
                end,
                desc = "Start OpenCode server",
            },
        },
        config = function(_, opts)
            require("config.plugins.opencode").setup(opts)
        end,
    },
}
