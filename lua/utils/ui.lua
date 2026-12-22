-- Native floating vim.ui.input (replaces snacks.input): a centered prompt
-- window over the command line. shortcut: opts.completion is ignored, add a
-- completion backend if a caller ever needs one.
local M = {}

local function input(opts, on_confirm)
    if not on_confirm then
        return
    end
    opts = opts or {}
    local prompt = (opts.prompt or "Input") .. ": "
    local default = opts.default ~= nil and tostring(opts.default) or nil

    local buf = vim.api.nvim_create_buf(false, true)
    local width = math.min(math.floor(vim.o.columns * 0.8), math.max(40, #prompt + (default and #default or 0) + 8))
    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        row = math.floor(vim.o.lines / 2) - 1,
        col = math.floor((vim.o.columns - width) / 2),
        width = width,
        height = 1,
        style = "minimal",
        border = "rounded",
        title = " " .. (opts.prompt or "Input") .. " ",
        title_pos = "center",
    })
    vim.bo[buf].buftype = "prompt"
    vim.fn.prompt_setprompt(buf, prompt)
    -- The prompt lives on line 1; prefilling the default as part of that line
    -- keeps prompt_setcallback's text stripping correct.
    if default and default ~= "" then
        vim.api.nvim_buf_set_lines(buf, 0, -1, true, { prompt .. default })
        vim.api.nvim_win_set_cursor(win, { 1, #prompt + #default })
    end

    local done = false
    local function finish(value)
        if done then
            return
        end
        done = true
        if vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_win_close(win, true)
        end
        if vim.api.nvim_buf_is_valid(buf) then
            vim.api.nvim_buf_delete(buf, { force = true })
        end
        on_confirm(value)
    end

    vim.fn.prompt_setcallback(buf, function(text)
        finish(text ~= "" and text or (default or ""))
    end)
    local close = vim.keymap.set
    close("i", "<Esc>", function()
        finish(nil)
    end, { buffer = buf })
    close("i", "<C-c>", function()
        finish(nil)
    end, { buffer = buf })
    vim.cmd("startinsert")
end

M.setup = function()
    vim.ui.input = input
end

return M
