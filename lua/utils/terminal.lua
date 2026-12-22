-- Native persistent per-tab terminal toggle: replaces toggleterm.
-- One terminal buffer per tabpage (vim.t.user_term_buf), toggled with :Term;
-- closing the window hides the buffer but keeps the shell alive.
local M = {}

-- Window showing the tab's terminal buffer, if any.
local function term_win(buf)
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if vim.api.nvim_win_get_buf(win) == buf then
            return win
        end
    end
    return nil
end

M.toggle = function()
    local buf = vim.t.user_term_buf
    if buf and not vim.api.nvim_buf_is_valid(buf) then
        buf = nil
        vim.t.user_term_buf = nil
    end
    if buf then
        local win = term_win(buf)
        if win then
            -- pcall: fails when the terminal is the tab's only window.
            pcall(vim.api.nvim_win_close, win, false)
            return
        end
        -- Bottom split via the existing splitbelow option.
        vim.cmd("15split")
        vim.api.nvim_win_set_buf(0, buf)
        return
    end
    vim.cmd("15split")
    -- :terminal has no ++cwd modifier; anchor the split to the project root.
    local root = require("utils.root").root(0)
    local cwd = vim.uv.cwd()
    if root and root ~= cwd then
        vim.api.nvim_set_current_dir(root)
    end
    vim.cmd("terminal")
    if cwd and root and root ~= cwd then
        vim.api.nvim_set_current_dir(cwd)
    end
    buf = vim.api.nvim_get_current_buf()
    vim.bo[buf].bufhidden = "hide"
    vim.bo[buf].buflisted = false
    vim.t.user_term_buf = buf
end

-- Send text to the tab terminal, if it exists.
M.send = function(lines)
    local buf = vim.t.user_term_buf
    if not (buf and vim.api.nvim_buf_is_valid(buf)) then
        return
    end
    if type(lines) == "string" then
        lines = { lines }
    end
    vim.fn.chansend(vim.bo[buf].channel, table.concat(lines, "\n") .. "\n")
end

-- Single global floating terminal for one long-running command (e.g. lazygit):
-- toggling the window hides it without killing the command; the next call
-- after the command exits starts it fresh.
local float_win, float_buf = nil, nil

local function float_config(opts)
    local width = math.floor(vim.o.columns * (opts.width_ratio or 0.8))
    local height = math.floor(vim.o.lines * (opts.height_ratio or 0.8))
    return {
        relative = "editor",
        width = width,
        height = height,
        row = math.floor((vim.o.lines - height) / 2),
        col = math.floor((vim.o.columns - width) / 2),
        border = opts.border or "rounded",
    }
end

M.float = function(cmd, opts)
    opts = opts or {}
    local argv = type(cmd) == "table" and cmd or vim.split(cmd, " ", { plain = true, trimempty = true })
    if float_buf and not vim.api.nvim_buf_is_valid(float_buf) then
        float_win, float_buf = nil, nil
    end
    if float_buf then
        if float_win and vim.api.nvim_win_is_valid(float_win) then
            vim.api.nvim_win_close(float_win, false)
            return
        end
        -- Reopen the running command's buffer; never restart it.
        float_win = vim.api.nvim_open_win(float_buf, true, float_config(opts))
        vim.api.nvim_set_option_value("winblend", 3, { win = float_win })
        return
    end
    local buf = vim.api.nvim_create_buf(false, true)
    float_buf = buf
    float_win = vim.api.nvim_open_win(buf, true, float_config(opts))
    vim.api.nvim_set_option_value("winblend", 3, { win = float_win })
    -- Anchor to the project root like M.toggle.
    local root = require("utils.root").root(0)
    local cwd = vim.uv.cwd()
    if root and root ~= cwd then
        vim.api.nvim_set_current_dir(root)
    end
    vim.bo[buf].bufhidden = "hide"
    vim.bo[buf].buflisted = false
    vim.fn.termopen(argv, {
        on_exit = function()
            vim.schedule(function()
                if float_win and vim.api.nvim_win_is_valid(float_win) then
                    vim.api.nvim_win_close(float_win, true)
                end
                if float_buf and vim.api.nvim_buf_is_valid(float_buf) then
                    vim.api.nvim_buf_delete(float_buf, { force = true })
                end
                float_win, float_buf = nil, nil
            end)
        end,
    })
    vim.bo[buf].buftype = "terminal"
    if root and root ~= cwd then
        vim.api.nvim_set_current_dir(cwd)
    end
end

-- Named persistent side terminal at the right edge (e.g. the opencode server).
-- Mirrors the old snacks.terminal.open(cmd, { win = { position = "right" } }).
local side_terms = {}

M.side = function(cmd, opts)
    opts = opts or {}
    local argv = type(cmd) == "table" and cmd or vim.split(cmd, " ", { plain = true, trimempty = true })
    local st = side_terms[cmd]
    if st then
        if st.buf and not vim.api.nvim_buf_is_valid(st.buf) then
            side_terms[cmd] = nil
        elseif st.win and vim.api.nvim_win_is_valid(st.win) then
            -- Already running and visible: idempotent open.
            if opts.enter ~= false then
                vim.api.nvim_set_current_win(st.win)
            end
            return
        end
    end
    local prev = vim.api.nvim_get_current_win()
    vim.cmd("botright 50vsplit")
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_win_set_buf(0, buf)
    vim.bo[buf].bufhidden = "hide"
    vim.bo[buf].buflisted = false
    vim.fn.termopen(argv, {
        on_exit = function()
            vim.schedule(function()
                local s = side_terms[cmd]
                if s then
                    if s.win and vim.api.nvim_win_is_valid(s.win) then
                        vim.api.nvim_win_close(s.win, true)
                    end
                    if s.buf and vim.api.nvim_buf_is_valid(s.buf) then
                        vim.api.nvim_buf_delete(s.buf, { force = true })
                    end
                end
                side_terms[cmd] = nil
            end)
        end,
    })
    vim.bo[buf].buftype = "terminal"
    side_terms[cmd] = { win = vim.api.nvim_get_current_win(), buf = buf }
    if opts.enter == false then
        vim.api.nvim_set_current_win(prev)
    end
end

vim.api.nvim_create_user_command("Term", function()
    M.toggle()
end, { nargs = 0, desc = "Toggle tab terminal" })

return M
