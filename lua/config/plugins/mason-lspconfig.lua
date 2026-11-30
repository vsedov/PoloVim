return {
    opts = {
        -- lspconfig SERVER names (mason-lspconfig maps them to mason packages).
        ensure_installed = {
            "lua_ls",
            "basedpyright",
            "ruff",
            "clangd",
            "texlab",
            "ltex_plus",
        },
        -- julia-lsp is still installed from the old config; never auto-enable it.
        automatic_enable = { exclude = { "julials" } },
    },
    setup = function(opts)
        -- Server settings must exist before mason-lspconfig auto-enables the servers.
        vim.lsp.config("lua_ls", {
            settings = {
                Lua = {
                    runtime = { version = "LuaJIT" },
                    workspace = {
                        library = { vim.env.VIMRUNTIME },
                        checkThirdParty = false,
                    },
                    telemetry = { enable = false },
                    codeLens = { enable = false },
                    hint = { enable = false },
                    format = { enable = false },
                    completion = { keywordSnippet = "Replace", callSnippet = "Replace" },
                },
            },
        })

        -- basedpyright reports no diagnostics; ruff owns linting and diagnostics.
        vim.lsp.config("basedpyright", {
            settings = {
                basedpyright = { typeCheckingMode = "standard" },
                pyright = { disableOrganizeImports = true },
                python = { analysis = { ignore = { "*" } } },
            },
        })

        vim.lsp.config("clangd", {
            cmd = {
                "clangd",
                "-j=16",
                "--background-index",
                "--clang-tidy",
                "--fallback-style=llvm",
                "--all-scopes-completion",
                "--completion-style=detailed",
                "--header-insertion=iwyu",
                "--header-insertion-decorators",
                "--pch-storage=memory",
            },
        })

        -- Prose grammar for LaTeX; the math-safe choice where harper is not.
        -- ~0.5 GB RSS, hence checkFrequency = "save" for thesis-sized files.
        vim.lsp.config("ltex_plus", {
            filetypes = { "tex", "plaintex", "bib", "markdown" },
            root_markers = { ".git", "latexmkrc", ".latexmkrc" },
            settings = {
                ltex = {
                    language = "en-GB",
                    checkFrequency = "save",
                    completionEnabled = false, -- blink already completes
                    dictionary = { ["en-GB"] = { "Neovim", "LaTeX", "BibTeX" } },
                    disabledRules = { ["en-GB"] = { "EN_QUOTES", "WHITESPACE_RULE" } },
                    latex = {
                        commands = { ["\\todo{}"] = "ignore" },
                        environments = { verbatim = "ignore", lstlisting = "ignore", minted = "ignore" },
                    },
                },
            },
        })

        require("mason-lspconfig").setup(opts)
    end,
}
