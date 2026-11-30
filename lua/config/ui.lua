-- Native 0.12 UI upgrades, no plugins involved.
-- Delete this file (and its require in init.lua) to fall back to the classic UI.

-- ui2: the redesigned core messages + cmdline UI — the noice.nvim successor
-- built into nvim 0.12 ("avoids 'Press ENTER', highlights the cmdline as you type").
pcall(function()
    require("vim._core.ui2").enable()
end)

-- Multi-line diagnostics on the cursor line instead of cramped virtual_text.
vim.diagnostic.config({
    virtual_text = false,
    virtual_lines = { current_line = true },
})
