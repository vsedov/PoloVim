return {
    init = function()
        vim.g.tex_flavor = "latex"
        -- vimtex HEAD gates on nvim-0.12.4; this box runs 0.12.0-dev.
        -- Remove once Neovim catches up.
        vim.g.vimtex_version_check = 0
        vim.g.vimtex_view_method = "zathura"
        vim.g.vimtex_compiler_method = "latexmk"
        vim.g.vimtex_compiler_latexmk = {
            build_dir = "build",
            callback = 1,
            continuous = 1,
            executable = "latexmk",
            hooks = {},
            options = {
                "-pdf",
                "-shell-escape",
                "-verbose",
                "-file-line-error",
                "-synctex=1",
                "-pvc",
                "-interaction=nonstopmode",
            },
        }
        vim.g.vimtex_quickfix_mode = 0
        vim.g.vimtex_imaps_enabled = 1
        vim.g.vimtex_toc_config = {
            name = "TOC",
            layers = { "content", "todo" },
            resize = 1,
            split_width = 50,
            todo_sorted = 0,
            show_help = 1,
            show_numbers = 1,
            mode = 2,
        }
        vim.g.vimtex_quickfix_ignore_filters = {
            "Underfull",
            "Overfull",
            "undefined references",
            "(re)run Biber",
            "Unused global option(s)",
        }
        vim.g.vimtex_quickfix_autoclose_after_keystrokes = 4
        vim.g.tex_conceal = "abdmg"
    end,
    setup = function()
        vim.opt.conceallevel = 2
    end,
}
