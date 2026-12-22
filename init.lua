-- Leader keys must exist before any plugin is loaded.
vim.g.mapleader = " "
vim.g.maplocalleader = ","

-- vim.pack owns plugins; without this, distro start packages
-- (/usr/share/nvim/site) shadow the managed copies (e.g. treesitter).
vim.opt.packpath = vim.fn.stdpath("data") .. "/site," .. vim.env.VIMRUNTIME

-- Native module bytecode cache; before any require() so config modules benefit.
vim.loader.enable()

-- Builtin plugins this config never uses.
vim.g.loaded_tar = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_zipPlugin = 1
vim.g.loaded_getscript = 1
vim.g.loaded_getscriptPlugin = 1
vim.g.loaded_vimball = 1
vim.g.loaded_vimballPlugin = 1
vim.g.loaded_matchit = 1
vim.g.loaded_2html_plugin = 1
vim.g.loaded_logiPat = 1
vim.g.loaded_rrhelper = 1
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_netrwSettings = 1
vim.g.loaded_netrwFileHandlers = 1

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.ui")

-- Native UI replacements (former snacks.input / snacks.zen).
require("utils.ui").setup()
require("utils.zen")

-- Plugin specs: every lua/plugins/*.lua returns a list for config.pack.
local specs = {}
for _, f in ipairs(vim.fn.glob(vim.fn.stdpath("config") .. "/lua/plugins/*.lua", true, true)) do
    vim.list_extend(specs, require("plugins." .. vim.fn.fnamemodify(f, ":t:r")))
end
require("config.pack").setup({ specs = specs, colorscheme = "kanagawa-paper", debug = true })

require("config.submodes")
