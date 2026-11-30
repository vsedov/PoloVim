-- Bootstrap lazy.nvim, then let it manage everything under lua/plugins/.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "--branch=stable",
        "https://github.com/folke/lazy.nvim.git",
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    spec = { { import = "plugins" } },
    lockfile = vim.fn.stdpath("config") .. "/lazy-lock.json",
    install = { colorscheme = { "kanagawa-paper" } },
    change_detection = { notify = false },
})
