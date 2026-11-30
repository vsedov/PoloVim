return {
    opts = {
        styles = {
            functions = { italic = true },
            keyword = { italic = true },
            statement = { bold = true },
        },
        overrides = function()
            return {
                Pmenu = { fg = "NONE", bg = "NONE" },
                NormalFloat = { bg = "NONE" },
            }
        end,
    },
    setup = function(opts)
        require("kanagawa-paper").setup(opts)
        vim.cmd.colorscheme("kanagawa-paper")
    end,
}
