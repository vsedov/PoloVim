return {
    setup = function()
        require("hlslens").setup({
            calm_down = true,
            nearest_only = true,
            nearest_float_when = "auto",
        })

        local kopts = { noremap = true, silent = true }
        vim.keymap.set(
            "n",
            "n",
            [[<Cmd>execute('normal! ' . v:count1 . 'n')<CR><Cmd>lua require('hlslens').start()<CR>]],
            kopts
        )
        vim.keymap.set(
            "n",
            "N",
            [[<Cmd>execute('normal! ' . v:count1 . 'N')<CR><Cmd>lua require('hlslens').start()<CR>]],
            kopts
        )
        for _, key in ipairs({ "*", "#", "g*", "g#" }) do
            vim.keymap.set("n", key, key .. [[<Cmd>lua require('hlslens').start()<CR>]], kopts)
        end
    end,
}
