-- Native project-root helper: replaces the old vim-rooter plugin with
-- vim.fs.root. On BufEnter it cds to the current file's project root,
-- keeping terminals/pickers/project-wide greps anchored to the project.
local M = {}

M.markers = {
    ".git",
    "pyproject.toml",
    "setup.py",
    "requirements.txt",
    "Makefile",
    "flake.nix",
    "stack.yaml",
    "CMakeLists.txt",
    "latexmkrc",
    ".latexmkrc",
}

M.root = function(bufnr)
    return vim.fs.root(bufnr or 0, M.markers)
end

M.cd = function()
    -- Scratch/no-name buffers keep the current directory.
    if vim.api.nvim_buf_get_name(0) == "" then
        return
    end
    local root = M.root(0)
    if root and root ~= vim.uv.cwd() then
        vim.api.nvim_set_current_dir(root)
    end
end

return M
