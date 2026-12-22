-- Mini.clue: which-key replacement. Shows leader groups plus built-in key
-- clues (g, marks, windows, completion).
local miniclue = require("mini.clue")

local M = {}

-- Leader groups mirroring the old which-key spec. The dead <leader>b and
-- <leader>q groups are dropped; harpoon is back at <leader>h.
local groups = {
    { keys = "<leader>c", desc = "+code" },
    { keys = "<leader>f", desc = "+find" },
    { keys = "<leader>g", desc = "+git" },
    { keys = "<leader>h", desc = "+harpoon" },
    { keys = "<leader>l", desc = "+latex" },
    { keys = "<leader>n", desc = "+notes" },
    { keys = "<leader>o", desc = "+opencode" },
    { keys = "<leader>p", desc = "+python" },
    { keys = "<leader>r", desc = "+run" },
    { keys = "<leader>s", desc = "+search" },
    { keys = "<leader>t", desc = "+terminal" },
    { keys = "<leader>u", desc = "+ui" },
    { keys = "<leader>x", desc = "+diagnostics / quickfix" },
}

local window = {
    delay = 200, -- which-key's default popup delay
    config = { width = "auto", border = "rounded" }, -- modern which-key preset
}

M.opts = {
    triggers = {
        { mode = { "n", "x" }, keys = "<leader>" },
        { mode = { "n", "x" }, keys = "g" },
        { mode = { "n", "x" }, keys = "'" },
        { mode = { "n", "x" }, keys = "`" },
        { mode = "n", keys = "<C-w>" },
        { mode = "i", keys = "<C-x>" },
    },
    clues = {
        miniclue.gen_clues.g(),
        miniclue.gen_clues.marks(),
        miniclue.gen_clues.windows(),
        miniclue.gen_clues.builtin_completion(),
        groups,
    },
    window = window,
}

-- Mini.clue has no buffer-local clue generator, and its popup only lists keys
-- that start with the trigger. List buffer-local maps in a picker instead.
local buffer_keymaps = function()
    local res, seen = {}, {}
    for _, mode in ipairs({ "n", "x" }) do
        for _, map in ipairs(vim.api.nvim_buf_get_keymap(0, mode)) do
            if (map.desc or "") ~= "" and not seen[map.lhs] then
                seen[map.lhs] = true
                table.insert(res, { lhs = map.lhs, desc = map.desc })
            end
        end
    end
    return res
end

M.buffer_local_keymaps = function()
    local format_item = function(item)
        return string.format("%-24s %s", item.lhs, item.desc)
    end
    vim.ui.select(buffer_keymaps(), { prompt = "Buffer local keymaps", format_item = format_item }, function(item)
        if item == nil then
            return
        end
        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(item.lhs, true, true, false), "m", false)
    end)
end

M.setup = function()
    require("mini.clue").setup(M.opts)
    vim.keymap.set("n", "<leader>?", M.buffer_local_keymaps, { desc = "Buffer local keymaps" })
end

return M
