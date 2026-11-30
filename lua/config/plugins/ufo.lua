return {
    setup = function()
        vim.o.foldenable = true
        vim.o.foldlevel = 99
        vim.o.foldlevelstart = 99
        vim.o.foldcolumn = "1"

        require("ufo").setup({
            provider_selector = function()
                return { "treesitter", "indent" }
            end,
        })
    end,
}
