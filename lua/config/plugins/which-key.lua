return {
    opts = {
        preset = "modern",
        spec = {
            { "<leader>b", group = "buffers" },
            { "<leader>c", group = "code" },
            { "<leader>f", group = "find" },
            { "<leader>g", group = "git" },
            { "<leader>h", group = "harpoon" },
            { "<leader>l", group = "latex" },
            { "<leader>n", group = "notes" },
            { "<leader>o", group = "opencode" },
            { "<leader>p", group = "python" },
            { "<leader>q", group = "diagnostics" },
            { "<leader>r", group = "run" },
            { "<leader>s", group = "search" },
            { "<leader>t", group = "terminal" },
            { "<leader>u", group = "ui" },
            { "<leader>x", group = "diagnostics / quickfix" },
            {
                "<leader>?",
                function()
                    require("which-key").show({ global = false })
                end,
                desc = "Buffer local keymaps",
            },
        },
    },
}
