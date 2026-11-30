return {
    setup = function()
        require("luasnip").config.setup({ enable_autosnippets = true })
        -- friendly-snippets ships on the runtimepath, so a plain lazy_load covers it.
        require("luasnip.loaders.from_vscode").lazy_load()
        require("luasnip.loaders.from_vscode").lazy_load({
            paths = { vim.fn.stdpath("config") .. "/snippets" },
        })
        require("luasnip.loaders.from_lua").lazy_load({
            paths = { vim.fn.stdpath("config") .. "/snippets" },
        })
    end,
}
