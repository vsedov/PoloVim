-- Native async :Make — runs a build command and streams output into the
-- quickfix list, parsed with the buffer's errorformat.
-- Port of the old rocks-era asyncmake helper on modern job callbacks.
local M = {}

local job = nil

M.make = function(cmd)
    if job then
        vim.notify("asyncmake: a build is already running", vim.log.levels.WARN)
        return
    end
    cmd = vim.fn.expandcmd(cmd or vim.b.makeprg or vim.opt.makeprg:get())

    local bufnr = vim.api.nvim_get_current_buf()
    -- 0.12: buffer-scoped errorformat reads back empty; use the global value.
    local efm = vim.api.nvim_get_option_value("errorformat", {})
    -- Relative compiler paths in the quickfix resolve against the cwd at
    -- setqflist time; keep the launch directory (utils.root may cd meanwhile).
    local launch_dir = vim.uv.cwd()
    local lines = {}

    local on_event = function(_, data, event)
        if event == "stdout" or event == "stderr" then
            vim.list_extend(lines, data)
        end
        if event == "exit" then
            job = nil
            vim.schedule(function()
                local cwd = vim.uv.cwd()
                if cwd ~= launch_dir then
                    vim.api.nvim_set_current_dir(launch_dir)
                end
                vim.fn.setqflist({}, " ", { title = cmd, lines = lines, efm = efm })
                if cwd ~= launch_dir then
                    vim.api.nvim_set_current_dir(cwd)
                end
                vim.api.nvim_exec_autocmds("QuickFixCmdPost", {})
                -- cwindow opens the list only when something matched the errorformat.
                vim.cmd("cwindow")
            end)
        end
    end

    job = vim.fn.jobstart(cmd, {
        on_stdout = on_event,
        on_stderr = on_event,
        on_exit = on_event,
        stdout_buffered = true,
        stderr_buffered = true,
    })
    if job <= 0 then
        job = nil
        vim.notify("asyncmake: failed to start " .. cmd, vim.log.levels.ERROR)
    end
end

vim.api.nvim_create_user_command("Make", function(opts)
    M.make(#opts.fargs > 0 and table.concat(opts.fargs, " ") or nil)
end, { nargs = "*", desc = "Async build, output to quickfix" })

return M
