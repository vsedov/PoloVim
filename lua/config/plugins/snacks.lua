return {
    opts = {
        input = { enabled = true },
        -- No standalone select module in installed snacks; vim.ui.select is
        -- served by telescope-ui-select.nvim instead.
        notifier = { enabled = true },
        terminal = {
            enabled = true,
            -- Vertical split on the right; the opencode server start reuses this.
            win = { position = "right" },
        },
        picker = { enabled = false },
        explorer = { enabled = false },
        statuscolumn = { enabled = false },
        -- Start screen; recent-files/projects fall back to telescope because
        -- the picker module is disabled.
        dashboard = {
            enabled = true,
            preset = {
                keys = {
                    { icon = " ", key = "f", desc = "Find File", action = ":Telescope find_files" },
                    { icon = " ", key = "g", desc = "Live grep", action = ":Telescope live_grep_args" },
                    { icon = " ", key = "b", desc = "Buffers", action = ":Telescope buffers" },
                    { icon = "󱞁 ", key = "n", desc = "Neorg journal", action = ":Neorg journal today" },
                },
            },
        },
        -- Distraction-free writing for LaTeX/norg: :Zen
        zen = {
            enabled = true,
            toggles = { dim = true, wrap = true, spell = true },
        },
        dim = { enabled = true },
        -- Experimental upstream; delete this line if it feels off.
        scroll = { enabled = true },
    },
}
