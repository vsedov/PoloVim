local api = vim.api

local function safe_require(module)
    local ok, result = pcall(require, module)
    if not ok then
        vim.schedule(function()
            vim.notify(("PoloVim: skipped %s: %s"):format(module, result), vim.log.levels.WARN)
        end)
    end
    return ok, result
end

local function disable_distribution_plugins()
    vim.g.loaded_tar = 1
    vim.g.loaded_tarPlugin = 1
    vim.g.loaded_zipPlugin = 1
    vim.g.loaded_getscript = 1
    vim.g.loaded_getscriptPlugin = 1
    vim.g.loaded_vimball = 1
    vim.g.loaded_vimballPlugin = 1
    vim.g.loaded_matchit = 1
    vim.g.loaded_matchparen = 0
    vim.g.loaded_2html_plugin = 1
    vim.g.loaded_logiPat = 1
    vim.g.loaded_rrhelper = 1
    vim.g.loaded_netrw = 1
    vim.g.loaded_netrwPlugin = 1
    vim.g.loaded_netrwSettings = 1
    vim.g.loaded_netrwFileHandlers = 1
    vim.g.loaded_node_provider = 1
end

local function set_leaders()
    vim.g.mapleader = " "
    vim.g.maplocalleader = ","
    vim.keymap.set({ "n", "x" }, " ", "<Nop>", { noremap = true })
    vim.keymap.set("n", "<esc>", function()
        pcall(function()
            require("notify").dismiss()
        end)
        vim.cmd.nohlsearch()
    end)
end

local function add_filetypes()
    if not vim.filetype then
        return
    end

    vim.filetype.add({
        extension = {
            lock = "yaml",
        },
        filename = {
            ["NEOGIT_COMMIT_EDITMSG"] = "NeogitCommitMessage",
            [".psqlrc"] = "conf",
            ["go.mod"] = "gomod",
            [".gitignore"] = "conf",
            ["launch.json"] = "jsonc",
            Podfile = "ruby",
            Brewfile = "ruby",
        },
        pattern = {
            [".*%.conf"] = "conf",
            [".*%.theme"] = "conf",
            [".*%.gradle"] = "groovy",
            [".*%.env%..*"] = "env",
        },
    })
end

local function configure_rocks_paths()
    local install_location = vim.fs.joinpath(vim.fn.stdpath("data"), "rocks")
    local rocks_config = {
        rocks_path = vim.fs.normalize(install_location),
    }

    vim.g.rocks_nvim = rocks_config

    local luarocks_path = {
        vim.fs.joinpath(rocks_config.rocks_path, "share", "lua", "5.1", "?.lua"),
        vim.fs.joinpath(rocks_config.rocks_path, "share", "lua", "5.1", "?", "init.lua"),
    }
    package.path = package.path .. ";" .. table.concat(luarocks_path, ";")

    local luarocks_cpath = {
        vim.fs.joinpath(rocks_config.rocks_path, "lib", "lua", "5.1", "?.so"),
        vim.fs.joinpath(rocks_config.rocks_path, "lib64", "lua", "5.1", "?.so"),
    }
    package.cpath = package.cpath .. ";" .. table.concat(luarocks_cpath, ";")

    vim.opt.runtimepath:append(
        vim.fs.joinpath(rocks_config.rocks_path, "lib", "luarocks", "rocks-5.1", "rocks.nvim", "*")
    )
end

local function bootstrap_rocks()
    configure_rocks_paths()
    if pcall(require, "rocks") then
        return
    end

    local rocks_location = vim.fs.joinpath(vim.fn.stdpath("cache"), "rocks.nvim")
    if not vim.uv.fs_stat(rocks_location) then
        vim.fn.system({
            "git",
            "clone",
            "--filter=blob:none",
            "https://github.com/lumen-oss/rocks.nvim",
            rocks_location,
        })
    end

    assert(vim.v.shell_error == 0, "rocks.nvim installation failed. Try exiting and re-entering Neovim.")
    vim.cmd.source(vim.fs.joinpath(rocks_location, "bootstrap.lua"))
    vim.fn.delete(rocks_location, "rf")
end

local function load_core()
    if vim.loader then
        vim.loader.enable()
    end

    _G.lambda = _G.lambda or {}
    _G.rocks = _G.rocks or {}
    lambda.use_rocks = true

    safe_require("core.lux")
    local lux = package.loaded["core.lux"]
    if lux then
        lux.setup()
    end

    safe_require("lambda")
    safe_require("rocks_utils")
    safe_require("core.globals")

    disable_distribution_plugins()
    set_leaders()

    safe_require("core.options")
    safe_require("core.autocmd")
    safe_require("core.autocmd_optional")
    safe_require("core.cmd")
    safe_require("keymaps")

    if lambda.use_rocks then
        bootstrap_rocks()
    else
        local ok, pack = safe_require("core.pack")
        if ok and pack.boot_strap then
            pack:boot_strap()
        end
    end

    add_filetypes()

    if vim.env.KITTY_SCROLLBACK_NVIM then
        vim.opt.spelllang = "en"
        vim.opt.spell = false
    end
end

load_core()
