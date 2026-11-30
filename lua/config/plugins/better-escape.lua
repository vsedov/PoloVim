return {
    opts = {
        timeout = vim.o.timeoutlen,
        mappings = {
            i = {
                j = { k = "<Esc>", j = "[]<esc>i" },
                ["K"] = { K = "()<esc>i" },
                ["A"] = { A = "<c-o>$" },
                ["I"] = { I = "<c-o>^" },
            },
            c = { j = { k = "<Esc>", j = "<Esc>" } },
            t = { j = { k = "<Esc>", j = "<Esc>" } },
            v = { j = { k = "<Esc>" } },
            s = { j = { k = "<Esc>" } },
        },
    },
}
