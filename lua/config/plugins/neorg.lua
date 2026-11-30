return {
    setup = function()
        require("neorg").setup({
            load = {
                ["core.defaults"] = {},
                ["core.concealer"] = {
                    config = {
                        icon_preset = "diamond",
                        icons = {
                            todo = {
                                done = { icon = "󰸞" },
                                on_hold = { icon = "󰏤" },
                                urgent = { icon = "󱈸" },
                                uncertain = { icon = "" },
                                recurring = { icon = "" },
                                pending = { icon = "" },
                            },
                        },
                    },
                },
                ["core.dirman"] = {
                    config = {
                        workspaces = {
                            home = "~/neorg",
                            personal = "~/neorg/personal",
                            work = "~/neorg/work",
                            notes = "~/neorg/notes",
                            phd = "~/Documents/PhD_Norg/",
                        },
                        index = "index.norg",
                        default_workspace = "phd",
                    },
                },
                ["core.journal"] = {
                    config = { workspace = "home", journal_folder = "journal", strategy = "nested" },
                },
                ["core.export"] = {},
                ["core.export.markdown"] = { config = { extensions = "all" } },
                -- interim-ls supplies the completion engine; blink consumes it through the shim LSP.
                -- This is not the nvim-cmp integration and needs no cmp source.
                ["core.completion"] = {
                    config = { engine = { module_name = "external.lsp-completion" } },
                },
                ["external.interim-ls"] = {
                    config = { completion_provider = { enable = true } },
                },
                ["core.integrations.telescope"] = {},
            },
        })
    end,
}
