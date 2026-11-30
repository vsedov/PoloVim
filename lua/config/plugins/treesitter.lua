local parsers = {
    "lua",
    "vim",
    "vimdoc",
    "query",
    "markdown",
    "markdown_inline",
    "latex",
    "python",
    "bash",
    "fish",
    "json",
    "yaml",
    "toml",
    "c",
    "cpp",
    "go",
    "rust",
    "java",
    "javascript",
    "typescript",
    "proto",
    "sql",
    "julia",
    "haskell",
}

return {
    setup = function()
        require("nvim-treesitter").install(parsers)

        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
            callback = function(args)
                pcall(vim.treesitter.start, args.buf)
            end,
        })
    end,
}
