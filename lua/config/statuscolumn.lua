-- Native statuscolumn: port of the heirline statuscolumn in
-- config/plugins/heirline.lua (signs, numbers, folds, gitsigns).
-- Click handlers use the statuscolumn %@fn@ ... %T label syntax.
local M = {}

local git_namespaces = {
    -- gitsigns v2 draws signs as extmarks in these namespaces (no vim signs anymore).
    vim.api.nvim_create_namespace("gitsigns_signs_"),
    vim.api.nvim_create_namespace("gitsigns_signs_staged"),
}

-- Pick up any gitsigns namespace created after this module was loaded.
local function resolve_namespaces()
    local seen = {}
    for _, id in ipairs(git_namespaces) do
        seen[id] = true
    end
    for name, id in pairs(vim.api.nvim_get_namespaces()) do
        if name:match("^gitsigns_signs_") and not seen[id] then
            table.insert(git_namespaces, id)
            seen[id] = true
        end
    end
end

local excluded_buftypes = { nofile = true, prompt = true, help = true, quickfix = true, terminal = true }
local excluded_filetypes = {
    alpha = true,
    codecompanion = true,
    harpoon = true,
    oil = true,
    lspinfo = true,
    toggleterm = true,
}

--- Highlight group of the gitsigns extmark sign on {lnum}, if any.
function M.git_hl(bufnr, lnum)
    for _, ns in ipairs(git_namespaces) do
        local ok, marks = pcall(vim.api.nvim_buf_get_extmarks, bufnr, ns, { lnum - 1, 0 }, { lnum - 1, -1 }, {
            limit = 1,
            details = true,
        })
        if ok and marks[1] then
            return marks[1][4].sign_hl_group
        end
    end
end

--- Map a sign highlight group to the statuscolumn git cell.
function M.cell(hl)
    return hl and ("%#" .. hl .. "#│") or " "
end

--- Git column cell: colored bar on changed lines, blank elsewhere.
function M.git_cell(bufnr, lnum)
    return M.cell(M.git_hl(bufnr or 0, lnum or vim.v.lnum))
end

--- Fold cell is inline in M.column so the option keeps the literal %C.

local function mouse_settle()
    local pos = vim.fn.getmousepos()
    if pos.winid == 0 or pos.line == 0 then
        return
    end
    vim.api.nvim_set_current_win(pos.winid)
    vim.api.nvim_win_set_cursor(0, { pos.line, 0 })
    return pos
end

function M.sign_click()
    local pos = mouse_settle()
    if not pos then
        return
    end
    vim.defer_fn(function()
        local placed = vim.fn.sign_getplaced(0, { group = "*", lnum = pos.line })[1]
        for _, sign in ipairs(placed and placed.signs or {}) do
            local name = sign.name or ""
            if name:match("^LspLightBulb") then
                return vim.lsp.buf.code_action()
            elseif name:match("^Diagnostic") then
                return vim.diagnostic.open_float()
            end
        end
        -- Diagnostics are extmarks in current Neovim.
        if #vim.diagnostic.get(0, { lnum = pos.line - 1 }) > 0 then
            vim.diagnostic.open_float()
        end
    end, 100)
end

function M.fold_click()
    local pos = mouse_settle()
    if not pos then
        return
    end
    local line = pos.line
    if vim.fn.foldlevel(line) <= vim.fn.foldlevel(line - 1) then
        return
    end
    local action = vim.fn.foldclosed(line) == -1 and "close" or "open"
    vim.cmd.execute("'" .. line .. "fold" .. action .. "'")
end

function M.git_click()
    local pos = mouse_settle()
    if not pos then
        return
    end
    vim.defer_fn(function()
        require("gitsigns").blame_line({ full = true })
    end, 100)
end

M.column = table.concat({
    "%@v:lua.require'config.statuscolumn'.sign_click@%s%T",
    "%=%4{v:virtnum ? '' : &nu ? (&rnu && v:relnum ? v:relnum : v:lnum) . ' ' : ''}",
    "%@v:lua.require'config.statuscolumn'.fold_click@%{%v:virtnum == 0 && foldlevel(v:lnum) > foldlevel(v:lnum - 1) ? '%C' : ' '%}%T",
    "%@v:lua.require'config.statuscolumn'.git_click@%{%v:lua.require'config.statuscolumn'.git_cell()%}%T",
})

local function excluded(bufnr)
    return excluded_buftypes[vim.bo[bufnr].buftype] or excluded_filetypes[vim.bo[bufnr].filetype]
end

local function apply(win)
    local bufnr = vim.api.nvim_win_get_buf(win)
    vim.wo[win].statuscolumn = excluded(bufnr) and "" or M.column
end

function M.setup()
    vim.o.statuscolumn = M.column
    resolve_namespaces()
    for _, win in ipairs(vim.api.nvim_list_wins()) do
        apply(win)
    end
    local group = vim.api.nvim_create_augroup("user_statuscolumn", { clear = true })
    vim.api.nvim_create_autocmd({ "WinEnter", "BufWinEnter" }, {
        group = group,
        callback = function()
            resolve_namespaces()
            apply(vim.api.nvim_get_current_win())
        end,
    })
end

return M
