return {
    opts = {
        keymap = {
            -- Ported from the old nvim-cmp mappings: Tab selects, Enter accepts,
            -- C-k/C-j drive snippets, C-f/C-d scroll or cycle a snippet choice.
            ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
            ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
            ["<CR>"] = { "accept", "fallback" },
            ["<C-k>"] = { "snippet_forward", "fallback" },
            ["<C-j>"] = { "snippet_backward", "fallback" },
            ["<M-j>"] = { "select_next", "fallback" },
            ["<M-k>"] = { "select_prev", "fallback" },
            ["<C-f>"] = { "scroll_documentation_down", "fallback" },
            ["<C-d>"] = { "scroll_documentation_up", "fallback" },
            ["<C-e>"] = { "hide", "fallback" },
            ["<C-space>"] = { "show", "fallback" },
        },
        appearance = { nerd_font_variant = "mono" },
        sources = {
            default = { "lsp", "path", "snippets", "buffer" },
        },
        snippets = { preset = "luasnip" },
        completion = {
            documentation = { auto_show = false },
            menu = {
                draw = {
                    columns = { { "kind_icon" }, { "label", gap = 1 } },
                    components = {
                        label = {
                            text = function(ctx)
                                return require("colorful-menu").blink_components_text(ctx)
                            end,
                            highlight = function(ctx)
                                return require("colorful-menu").blink_components_highlight(ctx)
                            end,
                        },
                    },
                },
            },
        },
        cmdline = { keymap = { preset = "inherit" } },
    },
}
