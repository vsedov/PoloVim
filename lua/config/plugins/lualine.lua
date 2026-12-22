-- lualine statusline: port of the heirline statusline in
-- config/plugins/heirline.lua (winbar stays with dropbar).
local M = {}

-- heirline's VimMode names, keyed by lualine's mode strings. The remaining
-- (NORMAL, INSERT, VISUAL, SELECT, REPLACE, COMMAND) already match.
local mode_names = {
    ["O-PENDING"] = "NORMAL",
    ["V-LINE"] = "VISUAL",
    ["V-BLOCK"] = "VISUAL",
    ["S-LINE"] = "SELECT",
    ["S-BLOCK"] = "SELECT",
    ["V-REPLACE"] = "REPLACE",
    EX = "Ex",
    TERMINAL = "TERM",
}

local function mode_fmt(mode)
    return mode_names[mode] or mode
end

local function git_branch()
    local head = vim.b.gitsigns_status_dict.head
    return "  " .. ((head == nil or head == "") and "main" or head) .. " "
end

local function git_branch_cond()
    return vim.b.gitsigns_status_dict ~= nil
end

local function lsp_attached()
    return #vim.lsp.get_clients({ bufnr = 0 }) > 0 and "  " or ""
end

local function encoding(enc)
    return enc ~= "" and enc or vim.o.enc
end

local function macro()
    local recording = vim.fn.reg_recording()
    return recording ~= "" and (" " .. recording .. " ") or ""
end

local function search_results()
    if vim.v.hlsearch == 0 then
        return ""
    end
    local ok, count = pcall(vim.fn.searchcount)
    if not (ok and count.total) then
        return ""
    end
    return string.format(" %d/%d ", count.current, math.min(count.total, count.maxcount))
end

local function ruler_click()
    local line = vim.api.nvim_win_get_cursor(0)[1]
    local total = vim.api.nvim_buf_line_count(0)
    if math.floor(line / total) > 0.5 then
        vim.cmd("normal! gg")
    else
        vim.cmd("normal! G")
    end
end

local function refresh()
    -- Deferred: on RecordingLeave, reg_recording() is still set while the
    -- autocmd runs, so refresh after the event has finished.
    vim.schedule(function()
        pcall(function()
            require("lualine").refresh({ force = true, place = { "statusline" } })
        end)
    end)
end

function M.setup()
    require("lualine").setup({
        options = {
            theme = "auto",
            disabled_filetypes = {
                statusline = {
                    "aerial",
                    "alpha",
                    "chatgpt",
                    "frecency",
                    "lazy",
                    "lazyterm",
                    "netrw",
                    "TelescopePrompt",
                    "undotree",
                },
                winbar = {},
            },
        },
        sections = {
            lualine_a = {
                { "mode", mode = 1, fmt = mode_fmt },
                -- Active submode (utils/submode.lua), e.g. "⟪ Window size ⟫".
                {
                    function()
                        return "⟪ " .. vim.g.user_submode .. " ⟫"
                    end,
                    cond = function()
                        return vim.g.user_submode ~= nil
                    end,
                    color = "WarningMsg",
                    padding = 0,
                },
            },
            lualine_b = { { git_branch, cond = git_branch_cond, padding = 0 } },
            lualine_c = {
                { "filename", symbols = { modified = "", readonly = "[-]", unnamed = "[No Name]" } },
                { lsp_attached, padding = 0 },
            },
            lualine_x = {
                { "filetype", fmt = string.lower },
                { "encoding", fmt = encoding },
                { macro, padding = 0 },
                { search_results, padding = 0, color = "Substitute" },
            },
            lualine_y = {},
            lualine_z = { { "%P/%2L", on_click = ruler_click } },
        },
    })

    -- lualine does not refresh on these events; without this the macro
    -- indicator stays stale while a recording is in progress.
    local group = vim.api.nvim_create_augroup("user_lualine_recording", { clear = true })
    vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
        group = group,
        callback = refresh,
    })
end

return M
