local M = {}

local function extend_path(field, pattern)
    if pattern and not package[field]:find(pattern, 1, true) then
        package[field] = pattern .. ";" .. package[field]
    end
end

function M.project_root()
    local source = debug.getinfo(1, "S").source:sub(2)
    return vim.fs.dirname(vim.fs.dirname(vim.fs.dirname(source)))
end

function M.tree()
    return vim.fs.joinpath(M.project_root(), ".lux", "5.1")
end

function M.setup()
    vim.fn.mkdir(M.tree(), "p")

    extend_path("path", vim.fs.joinpath(M.tree(), "share", "lua", "5.1", "?.lua"))
    extend_path("path", vim.fs.joinpath(M.tree(), "share", "lua", "5.1", "?", "init.lua"))
    extend_path("cpath", vim.fs.joinpath(M.tree(), "lib", "lua", "5.1", "?.so"))
    extend_path("cpath", vim.fs.joinpath(M.tree(), "lib64", "lua", "5.1", "?.so"))

    pcall(require, "lux.loader")
    vim.g.polovim_lux_tree = M.tree()
end

return M
