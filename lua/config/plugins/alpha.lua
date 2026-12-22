-- Alpha start screen (replaces snacks.dashboard). alpha autostarts on VimEnter
-- itself and skips when vim.fn.argc() > 0 (see alpha.lua should_skip_alpha).
local M = {}

M.setup = function()
    local dashboard = require("alpha.themes.dashboard")

    dashboard.section.header.val = {
        [[                              ]],
        [[  n e o v i m                 ]],
        [[                              ]],
    }

    dashboard.section.buttons.val = {
        dashboard.button("f", "  Find File", "<cmd>Telescope find_files<cr>"),
        dashboard.button("g", "  Live grep", "<cmd>Telescope live_grep_args<cr>"),
        dashboard.button("b", "  Buffers", "<cmd>Telescope buffers<cr>"),
        dashboard.button("n", "  Neorg journal", "<cmd>Neorg journal today<cr>"),
    }

    dashboard.section.footer.val = ""

    require("alpha").setup(dashboard.config)
end

return M
