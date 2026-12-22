-- Editor-generic autocmds. Plugin-specific behaviour belongs in plugin specs.
local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup("user_core", { clear = true })

-- Briefly highlight yanked text.
autocmd("TextYankPost", {
    group = augroup,
    callback = function()
        vim.hl.on_yank({ higroup = "Visual", timeout = 200, on_visual = false })
    end,
})

-- Restore the last cursor position when reopening a file.
autocmd("BufReadPost", {
    group = augroup,
    callback = function(args)
        local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
        local count = vim.api.nvim_buf_line_count(args.buf)
        if mark[1] > 0 and mark[1] <= count then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

-- Create missing parent directories on write.
autocmd("BufWritePre", {
    group = augroup,
    callback = function(args)
        local name = vim.api.nvim_buf_get_name(args.buf)
        if name ~= "" and not name:match("^%a+://") then
            vim.fn.mkdir(vim.fn.fnamemodify(name, ":p:h"), "p")
        end
    end,
})

-- Do not keep undo history for throwaway files.
autocmd("BufWritePre", {
    group = augroup,
    pattern = { "/tmp/*", "COMMIT_EDITMSG", "MERGE_MSG", "*.tmp", "*.bak" },
    callback = function()
        vim.opt_local.undofile = false
    end,
})

-- Pick up files changed outside Neovim.
autocmd({ "FocusGained", "BufEnter", "BufWinEnter", "BufRead" }, {
    group = augroup,
    command = "silent! checktime",
})

-- Save on focus loss, and keep windows balanced on resize.
autocmd("FocusLost", { group = augroup, command = "silent! wall" })
autocmd("VimResized", { group = augroup, command = "tabdo wincmd =" })

-- q closes the command-line window.
autocmd("CmdwinEnter", {
    group = augroup,
    callback = function()
        vim.keymap.set("n", "q", "<C-w>c", { buffer = true, nowait = true })
    end,
})

-- Open quickfix/location lists automatically.
autocmd("QuickFixCmdPost", { group = augroup, pattern = "[^l]*", command = "cwindow" })
autocmd("QuickFixCmdPost", { group = augroup, pattern = "l*", command = "lwindow" })

-- Terminal buffers: escape to normal mode and move between windows.
autocmd("TermOpen", {
    group = augroup,
    callback = function(args)
        local opts = { buffer = args.buf, silent = true }
        vim.keymap.set("t", "<esc>", "<C-\\><C-n>", opts)
        vim.keymap.set("t", "jk", "<C-\\><C-n>", opts)
        vim.keymap.set("t", "<C-h>", "<cmd>wincmd h<cr>", opts)
        vim.keymap.set("t", "<C-j>", "<cmd>wincmd j<cr>", opts)
        vim.keymap.set("t", "<C-k>", "<cmd>wincmd k<cr>", opts)
        vim.keymap.set("t", "<C-l>", "<cmd>wincmd l<cr>", opts)
    end,
})

-- Small filetype tweaks.
autocmd("FileType", {
    group = augroup,
    pattern = { "gitcommit", "gitrebase" },
    command = "setlocal bufhidden=delete",
})
autocmd("FileType", {
    group = augroup,
    pattern = { "markdown", "norg" },
    callback = function()
        vim.opt_local.spell = true
    end,
})
autocmd("FileType", {
    group = augroup,
    pattern = "qf",
    callback = function()
        vim.opt_local.buflisted = false
    end,
})

-- cd to the current file's project root (native vim-rooter replacement).
autocmd("BufEnter", {
    group = augroup,
    callback = function()
        require("utils.root").cd()
    end,
})

-- direnv.vim replacement: export .envrc into the session when entering a
-- directory that has one. Re-runs only when the cwd changes.
local last_direnv_dir = nil
autocmd({ "BufEnter", "DirChanged" }, {
    group = vim.api.nvim_create_augroup("user_direnv", { clear = true }),
    callback = function()
        if vim.fn.executable("direnv") == 0 then
            return
        end
        local dir = vim.uv.cwd() or vim.api.nvim_buf_get_name(0)
        if dir == "" or dir == last_direnv_dir then
            return
        end
        if #vim.fs.find(".envrc", { upward = true, path = dir }) == 0 then
            return
        end
        last_direnv_dir = dir
        vim.system({ "direnv", "export", "json" }, { text = true }, function(res)
            vim.schedule(function()
                if res.code ~= 0 and (not res.stdout or res.stdout == "") then
                    -- e.g. blocked .envrc; warns at most once per directory.
                    vim.notify("direnv: export failed in " .. dir, vim.log.levels.WARN)
                    return
                end
                local ok, env = pcall(vim.json.decode, res.stdout)
                if not ok then
                    -- Some direnv versions print warnings before the json.
                    local first = res.stdout:find("{", 1, true)
                    if first then
                        ok, env = pcall(vim.json.decode, res.stdout:sub(first))
                    end
                end
                if not ok or type(env) ~= "table" then
                    return
                end
                for key, value in pairs(env) do
                    -- Empty/null values unset the variable.
                    vim.fn.setenv(key, type(value) == "string" and value ~= "" and value or nil)
                end
            end)
        end)
    end,
})
