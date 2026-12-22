-- LSP: lspconfig v2 + mason, formatting, diagnostics UI and code-action helpers.
return {
    {
        src = "neovim/nvim-lspconfig",
    },

    {
        src = "mason-org/mason.nvim",
        opts = {},
    },

    {
        src = "mason-org/mason-lspconfig.nvim",
        dependencies = {
            "mason-org/mason.nvim",
            "neovim/nvim-lspconfig",
        },
        -- Server enabling runs after startup instead of on the boot path;
        -- LspAttach still fires for startup-opened buffers once enabled.
        defer = true,
        opts = function()
            return require("config.plugins.mason-lspconfig").opts
        end,
        config = function(_, opts)
            require("config.plugins.mason-lspconfig").setup(opts)
        end,
    },

    {
        src = "stevearc/conform.nvim",
        event = { "BufWritePre" },
        opts = function()
            return require("config.plugins.conform").opts
        end,
    },

    {
        src = "j-hui/fidget.nvim",
        event = "LspAttach",
        -- fidget's documented vim.notify integration (doc/fidget.txt,
        -- notification.override_vim_notify): notifications go through fidget.
        config = function()
            require("fidget").setup({
                notification = { override_vim_notify = true },
            })
        end,
    },

    {
        src = "aznhe21/actions-preview.nvim",
        dependencies = { "nvim-telescope/telescope.nvim" },
        keys = {
            {
                "<leader>ca",
                function()
                    require("actions-preview").code_actions()
                end,
                mode = { "n", "v" },
                desc = "Code actions (preview)",
            },
        },
        config = function(_, opts)
            require("config.plugins.actions-preview").setup(opts)
        end,
    },

    {
        src = "smjonas/inc-rename.nvim",
        keys = {
            {
                "<leader>cr",
                -- The engine has no `expr` key option; feed the same command line
                -- an expr mapping would have returned, leaving the cursor to edit it.
                function()
                    vim.api.nvim_feedkeys(vim.keycode(":IncRename " .. vim.fn.expand("<cword>")), "mt", false)
                end,
                desc = "Incremental rename",
            },
        },
        opts = {},
        -- module is "inc_rename"; the repo name is not the module.
        config = function(_, opts)
            require("inc_rename").setup(opts)
        end,
    },
}
