return {
    -- v2: setup() is optional, custom highlight names are removed and signs only take `text`.
    opts = {
        max_file_length = 1000000000,
        signs = {
            add = { text = "▌" },
            change = { text = "▌" },
            delete = { text = "▌" },
            topdelete = { text = "▌" },
            changedelete = { text = "▌" },
        },
        current_line_blame = false,
        current_line_blame_opts = { delay = 50 },
        count_chars = {
            "⒈",
            "⒉",
            "⒊",
            "⒋",
            "⒌",
            "⒍",
            "⒎",
            "⒏",
            "⒐",
            "⒑",
            "⒒",
            "⒓",
            "⒔",
            "⒕",
            "⒖",
            "⒗",
            "⒘",
            "⒙",
            "⒚",
            "⒛",
        },
        update_debounce = 50,
        _threaded_diff = true,
        word_diff = true,
        -- Signs render via the manual statuscolumn git bar; the %s sign cell
        -- would duplicate the glyph.
        signcolumn = false,
    },
}
