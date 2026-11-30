return {
    opts = {
        indent = {
            char = "│",
            tab_char = "│",
        },
        scope = {
            enabled = true,
            show_start = true,
            show_end = false,
            char = "▎",
        },
        exclude = {
            filetypes = {
                "help",
                "dashboard",
                "lazy",
                "log",
                "markdown",
                "norg",
                "org",
                "gitcommit",
                "TelescopePrompt",
                "undotree",
                "",
            },
            buftypes = { "terminal", "nofile", "quickfix", "prompt" },
        },
    },
}
