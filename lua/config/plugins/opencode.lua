return {
    setup = function()
        vim.g.opencode_opts = {
            server = {
                start = function()
                    -- Right-side named terminal (lua/utils/terminal.lua);
                    -- replaces the old snacks.terminal pane.
                    require("utils.terminal").side("opencode", { position = "right", enter = false })
                end,
            },
        }
    end,
}
