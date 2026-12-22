return {
    {
        src = "kiyoon/python-import.nvim",
        ft = "python",
        keys = {
            {
                "<leader>pi",
                function()
                    require("python_import.api").add_import_current_word_and_notify()
                end,
                mode = "n",
                desc = "Add python import",
            },
            {
                "<leader>pi",
                function()
                    require("python_import.api").add_import_current_selection_and_notify()
                end,
                mode = "x",
                desc = "Add python import from selection",
            },
        },
        -- The `python-import` CLI must be installed (`uv tool install python-import`); the plugin
        -- also works via basedpyright completions without it.
    },
    {
        src = "HakonHarnes/img-clip.nvim",
        cmd = { "PasteImage", "ImgClipDebug", "ImgClipConfig" },
        keys = { { "<leader>P", "<cmd>PasteImage<cr>", desc = "Paste clipboard image" } },
        opts = function()
            return require("config.plugins.img-clip").opts
        end,
    },

    {
        src = "luk400/vim-jukit",
        -- 0.12 maps *.ipynb to ft=json, so load by filename, not filetype.
        -- The engine splits "<Event> <pattern>" event strings into the autocmd
        -- pattern (same shape as lazy.nvim's event table here).
        event = { "BufReadPre *.ipynb" },
        -- Notebook-style cell execution; the old jbyuki/jukit lives here now.
        -- shortcut: smoke-test in kitty once (kitty remote-server quirk reported upstream).
    },
}
