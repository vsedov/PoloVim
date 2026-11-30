return {
    opts = {
        -- texlab implements formatting (latexindent): exclude LaTeX from
        -- format-on-save or every :w reflows the prose.
        format_on_save = function(bufnr)
            if vim.tbl_contains({ "tex", "plaintex", "bib" }, vim.bo[bufnr].filetype) then
                return nil
            end
            return { lsp_format = "fallback", timeout_ms = 500 }
        end,
    },
}
