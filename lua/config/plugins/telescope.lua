local actions = require("telescope.actions")
local action_layout = require("telescope.actions.layout")

return {
    opts = {
        defaults = {
            layout_strategy = "flex",
            layout_config = {
                horizontal = { preview_width = 0.55 },
            },
            preview = { hide_on_startup = true },
            cycle_layout_list = { "flex", "horizontal", "vertical", "bottom_pane", "center" },
            mappings = {
                n = {
                    ["q"] = actions.close,
                    ["<C-j>"] = actions.move_selection_next,
                    ["<C-k>"] = actions.move_selection_previous,
                    ["<C-a>"] = actions.send_to_qflist + actions.open_qflist,
                    ["<C-l>"] = action_layout.toggle_preview,
                    ["<C-d>"] = actions.preview_scrolling_down,
                    ["<C-u>"] = actions.preview_scrolling_up,
                },
                i = {
                    ["<C-j>"] = actions.move_selection_next,
                    ["<C-k>"] = actions.move_selection_previous,
                    ["<C-q>"] = actions.send_selected_to_qflist + actions.open_qflist,
                    ["<C-l>"] = action_layout.toggle_preview,
                    ["<C-d>"] = actions.preview_scrolling_down,
                    ["<C-u>"] = actions.preview_scrolling_up,
                },
            },
            file_ignore_patterns = {
                "^.git/",
                "^node_modules/",
                "^site-packages/",
                "%.jpg",
                "%.jpeg",
                "%.png",
                "%.otf",
                "%.ttf",
            },
        },
        pickers = {
            find_files = { hidden = true },
            live_grep = {
                file_ignore_patterns = { ".git/", "%.svg", "%.lock" },
                max_results = 2000,
            },
            buffers = {
                sort_mru = true,
                sort_lastused = true,
                ignore_current_buffer = true,
                previewer = false,
            },
            current_buffer_fuzzy_find = { previewer = false, shorten_path = false },
            extensions = {
                -- vim.ui.select via telescope (snacks has no standalone select module).
                ["ui-select"] = {
                    require("telescope.themes").get_dropdown({}),
                },
            },
            keymaps = { layout_config = { height = 18, width = 0.5 } },
        },
    },
    setup = function(opts)
        require("telescope").setup(opts)
        require("telescope").load_extension("fzf")
        require("telescope").load_extension("live_grep_args")
        require("telescope").load_extension("ui-select")
    end,
}
