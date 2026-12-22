-- Picker/QoL: quickfix buffer enhancements and inline diagnostics.
return {
    {
        -- bqf is zero-config (setup() only changes defaults); load on quickfix buffers.
        src = "kevinhwang91/nvim-bqf",
        ft = "qf",
    },
    {
        -- quicker.nvim: editable quickfix/loclist enhancements.
        src = "https://github.com/stevearc/quicker.nvim",
        ft = "qf",
        config = function()
            require("quicker").setup()
        end,
    },
    {
        src = "rachartier/tiny-inline-diagnostic.nvim",
        event = "LspAttach",
        -- Defaults are fine; config/ui.lua turns off the native virtual_lines so
        -- this is the only inline diagnostics renderer.
        config = function()
            require("tiny-inline-diagnostic").setup()
        end,
    },
    {
        -- fff: Rust-backed file/grep search (11k stars, SOTA 2026);
        -- telescope stays primary, these are the faster alternates.
        src = "dmtrKovalenko/fff",
        keys = {
            {
                "<leader>fF",
                function()
                    require("fff").find_files()
                end,
                desc = "FFF files (Rust engine)",
            },
            {
                "<leader>fG",
                function()
                    require("fff").live_grep()
                end,
                desc = "FFF live grep (Rust engine)",
            },
        },
        build = function(path)
            vim.cmd("packadd fff")
            -- Downloads the prebuilt binary, falls back to cargo build.
            require("fff.download").download_or_build_binary()
        end,
    },
    {
        -- tiny-glimmer: subtle operation glimmers (rename/undo flashes).
        src = "rachartier/tiny-glimmer.nvim",
        event = "VeryLazy",
        opts = {},
    },
    {
        -- pack-ui: floating vim.pack status/updater (mark rows, `u`/`U`).
        -- Its default <leader>p prefix clashes with the python group, so
        -- global maps are off and mapped under <leader>u instead.
        src = "jtprogru/pack-ui.nvim",
        cmd = { "PackStatus", "PackUpdate", "PackUpdateAll" },
        keys = {
            { "<leader>us", "<cmd>PackStatus<cr>", desc = "Plugins: status" },
            { "<leader>uU", "<cmd>PackUpdate<cr>", desc = "Plugins: update (pick)" },
        },
        config = function()
            require("pack_ui").setup({ keymaps = false })
        end,
    },
    {
        -- tobira: suggests vim commands you haven't tried, from your usage.
        src = "kamegoro/tobira.nvim",
        event = "VeryLazy",
        keys = {
            { "<leader>uT", "<cmd>TobiraStats<cr>", desc = "Tobira: usage stats" },
        },
        config = function()
            require("tobira").setup()
        end,
    },
    {
        -- vellum: live GitHub-style markdown preview (kitty images, mermaid).
        src = "blackhat-7/vellum.nvim",
        ft = "markdown",
        cmd = "Vellum",
        keys = {
            { "<leader>uv", "<cmd>Vellum<cr>", desc = "Markdown preview (vellum)" },
        },
        -- Renderer (npm ci + headless Chrome); builds fire before rtp, so
        -- packadd first, as with fff.
        build = function()
            vim.cmd("packadd vellum.nvim")
            vim.cmd("Vellum build")
        end,
        config = function()
            require("vellum").setup({})
        end,
    },
}
