-- LSP: lspconfig v2 + mason, formatting, diagnostics UI and code-action helpers.
return {
    {
        "neovim/nvim-lspconfig",
        lazy = false,
    },

    {
        "mason-org/mason.nvim",
        opts = {},
    },

    {
        "mason-org/mason-lspconfig.nvim",
        dependencies = {
            "mason-org/mason.nvim",
            "neovim/nvim-lspconfig",
        },
        opts = function()
            return require("config.plugins.mason-lspconfig").opts
        end,
        config = function(_, opts)
            require("config.plugins.mason-lspconfig").setup(opts)
        end,
    },

    {
        "stevearc/conform.nvim",
        event = { "BufWritePre" },
        opts = function()
            return require("config.plugins.conform").opts
        end,
    },

    {
        "j-hui/fidget.nvim",
        event = "LspAttach",
        opts = {},
    },

    {
        "folke/trouble.nvim",
        cmd = "Trouble",
        keys = {
            { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (Trouble)" },
            { "<leader>xq", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix list (Trouble)" },
        },
        opts = {},
    },

    {
        "aznhe21/actions-preview.nvim",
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
        "smjonas/inc-rename.nvim",
        keys = {
            {
                "<leader>cr",
                function()
                    return ":IncRename " .. vim.fn.expand("<cword>")
                end,
                expr = true,
                desc = "Incremental rename",
            },
        },
        opts = {},
    },
}
