-- Native writing-mode toggle (was snacks.zen + snacks.dim): wrap + spell for
-- prose buffers. shortcut: the scope dimming is not reimplemented, pair with
-- a dim plugin if it is ever missed.
local M = {}

M.toggle = function()
    vim.wo.wrap = not vim.wo.wrap
    vim.wo.spell = not vim.wo.spell
    vim.notify(("zen: wrap=%s spell=%s"):format(vim.wo.wrap, vim.wo.spell), vim.log.levels.INFO)
end

vim.api.nvim_create_user_command("Zen", function()
    M.toggle()
end, { desc = "Toggle writing mode (wrap + spell)" })

return M
