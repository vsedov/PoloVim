return {
    setup = function()
        vim.g.opencode_opts = {
            server = {
                start = function()
                    require("snacks.terminal").open("opencode", { win = { position = "right", enter = false } })
                end,
            },
        }
    end,
}
