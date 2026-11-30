return {
    -- v2 options: diffview is auto-detected, filewatcher replaces auto_refresh and the
    -- v1 notification/magit keys are gone.
    opts = {
        disable_signs = false,
        disable_context_highlighting = false,
        disable_hint = false,
        disable_insert_on_commit = false,
        signs = {
            section = { "", "" },
            item = { "▸", "▾" },
            hunk = { "", "" },
        },
        integrations = {
            telescope = true,
        },
    },
}
