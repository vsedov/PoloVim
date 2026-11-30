return {
    setup = function()
        require("illuminate").configure({
            providers = { "lsp", "treesitter", "regex" },
            delay = 100,
            filetypes_denylist = { "dirvish", "fugitive", "oil", "TelescopePrompt" },
            modes_denylist = {},
            under_cursor = true,
        })
    end,
}
