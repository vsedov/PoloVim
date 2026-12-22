-- Core keymaps only; plugin-specific maps live with their plugin specs.
local map = vim.keymap.set

-- Leader itself stays inert in normal/visual mode.
map({ "n", "x" }, "<Space>", "<Nop>", { desc = "Leader" })

-- Saving and quitting.
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Save" })
map("n", "<C-q>", "<cmd>wq<cr>", { desc = "Save and quit" })

-- Window navigation.
map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

-- Buffers and tabs.
map("n", "]b", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "[b", "<cmd>bprev<cr>", { desc = "Previous buffer" })
map("n", "<C-x>k", "<cmd>bdelete<cr>", { desc = "Delete buffer" })
map("n", "<leader><leader>L", "<C-^>", { desc = "Switch to last buffer" })
map("n", "]t", "<cmd>tabnext<cr>", { desc = "Next tab" })
map("n", "[t", "<cmd>tabprev<cr>", { desc = "Previous tab" })

-- Clear search highlight.
map("n", "<esc>", "<cmd>nohl<cr>", { desc = "Clear search highlight", silent = true })

-- Yank to end of line.
map("n", "Y", "y$", { desc = "Yank to end of line" })

-- Visual mode: search for the selection, and paste without clobbering the register.
map("x", "/", 'y/<C-R>"<cr>', { desc = "Search visual selection" })
map("x", "p", '"_dP', { desc = "Paste without yanking selection" })
map("x", "$", "g_", { desc = "End of line ignoring trailing whitespace" })

-- Smart linewise delete: keep the register when deleting empty lines.
map("x", "D", function()
    local lnum = vim.api.nvim_win_get_cursor(0)[1]
    local line = vim.api.nvim_buf_get_lines(0, lnum - 1, lnum, true)[1]
    return line:match("^%s*$") and '"_d' or "d"
end, { expr = true, desc = "Smart visual delete" })

-- Insert mode: break undo on punctuation instead of gluing whole runs.
for _, key in ipairs({ "!", ".", "?" }) do
    map("i", key, key .. "<C-g>u")
end

-- Command-line editing.
map("c", "<C-b>", "<Left>", { desc = "Cursor left" })
map("c", "<C-a>", "<Home>", { desc = "Start of line" })
map("c", "<C-e>", "<End>", { desc = "End of line" })
map("c", "<C-d>", "<Del>", { desc = "Delete character under cursor" })
map("c", "<C-h>", "<BS>", { desc = "Delete character before cursor" })
map("c", "<C-t>", [[<C-R>=expand("%:p:h") . "/" <CR>]], { desc = "Insert current directory" })
map("c", "::", [[<C-r>=fnameescape(expand('%:p:h'))<cr>/]], { desc = "Insert escaped current directory" })
map("c", "<C-f>", [[getcmdpos() > strlen(getcmdline()) ? &cedit : "\<Right>"]], {
    expr = true,
    desc = "Cursor right or open cmdline window",
})
map("c", "<C-k>", [[<C-\>e getcmdpos() == 1 ? '' : getcmdline()[:getcmdpos() - 2]<CR>]], {
    desc = "Delete to start of line",
})

-- Jump to column 0 unless the cursor sits after only whitespace.
local zero = [[getline('.')[0 : col('.') - 2] =~# '^\s\+$' ? '0' : '^']]
for _, mode in ipairs({ "n", "x", "o" }) do
    map(mode, "0", zero, { expr = true, desc = "Start of line / first non-blank" })
end

-- Folds and viewport.
map("n", "<leader>z", [[@=(foldlevel('.') ? 'za' : "\<Space>")<CR>]], { desc = "Toggle fold under cursor" })
map("n", "z<leader>", "zMzvzz", { desc = "Refocus folds" })
map("n", "z0", "zCzO", { desc = "Recursively open top fold" })
map("n", "zz", [[(winline() == (winheight(0) + 1) / 2) ? 'zt' : (winline() == 1) ? 'zb' : 'zz']], {
    expr = true,
    desc = "Cycle top/center/bottom",
})

-- Add blank lines / spaces without leaving normal mode.
map("n", "<leader>iO", [[<cmd>put! =repeat(nr2char(10), v:count1)<cr>'[]], { desc = "Add space above" })
map("n", "<leader>io", [[<cmd>put =repeat(nr2char(10), v:count1)<cr>]], { desc = "Add space below" })
map("n", "<leader>ii", "i <esc>l", { desc = "Insert space before", silent = true })
map("n", "<leader>ia", "a <esc>h", { desc = "Insert space after", silent = true })

-- Select the block just pasted, and show message history.
map("n", "gV", "`[v`]", { desc = "Select last pasted text", silent = true })
map("n", "g>", "<cmd>set nomore<bar>40messages<bar>set more<cr>", { desc = "Show message history" })

-- Native treesitter textobjects (lua/utils/textobj.lua): af/if, ac/ic.
local textobj = require("utils.textobj")
map({ "x", "o" }, "af", function()
    textobj.select("function", false)
end, { desc = "Around function" })
map({ "x", "o" }, "if", function()
    textobj.select("function", true)
end, { desc = "Inside function" })
map({ "x", "o" }, "ac", function()
    textobj.select("class", false)
end, { desc = "Around class" })
map({ "x", "o" }, "ic", function()
    textobj.select("class", true)
end, { desc = "Inside class" })

-- Async build to quickfix (lua/utils/asyncmake.lua registers the :Make command).
require("utils.asyncmake")
map("n", "<leader>m", "<cmd>Make<cr>", { desc = "Async make" })

-- Case conversion (lua/utils/case.lua); ga-prefixed like text-case.nvim
-- (intentionally shadows native ga). ga<motion> in normal, ga on the visual
-- selection.
for _, m in ipairs({
    { "gau", "upper", "UPPER CASE" },
    { "gal", "lower", "lower case" },
    { "gat", "title", "Title Case" },
    { "gas", "snake", "snake_case" },
    { "gac", "camel", "camelCase" },
    { "gap", "pascal", "PascalCase" },
    { "gak", "kebab", "kebab-case" },
    { "gan", "constant", "CONSTANT_CASE" },
    { "gad", "dot", "dot.case" },
}) do
    local lhs, target, desc = m[1], m[2], m[3]
    map("n", lhs, function()
        return require("utils.case").operatorprep(target)
    end, { expr = true, desc = desc })
    -- <esc> first so the '< '> marks are fresh when the callback runs.
    map("x", lhs, ([[<esc><cmd>lua require("utils.case").convert_selection("%s")<cr>]]):format(target), { desc = desc })
end

-- Diagnostics → quickfix (replaces trouble.nvim's two keys).
map("n", "<leader>xx", function()
    vim.diagnostic.setqflist({ open = true })
end, { desc = "Buffer diagnostics → quickfix" })
map("n", "<leader>xq", "<cmd>copen<cr>", { desc = "Open quickfix" })

-- Terminal (lua/utils/terminal.lua): requiring it registers :Term; the maps
-- replace the old toggleterm ones.
require("utils.terminal")
map("n", "<leader>tt", function()
    require("utils.terminal").toggle()
end, { desc = "Toggle tab terminal" })
map("n", "<leader>tg", function()
    require("utils.terminal").float("lazygit")
end, { desc = "Lazygit (float)" })
map("n", "<C-t>", function()
    require("utils.terminal").toggle()
end, { desc = "Toggle tab terminal" })
