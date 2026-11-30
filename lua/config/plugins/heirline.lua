-- Heirline statusline/statuscolumn (ported from the old config, winbar dropped:
-- dropbar owns the winbar) and dropbar.nvim for breadcrumbs.
local LeftSlantStart = { provider = "", hl = { fg = "bg", bg = "gray" } }
local LeftSlantEnd = { provider = "", hl = { fg = "gray", bg = "bg" } }
local RightSlantStart = { provider = "", hl = { fg = "gray", bg = "bg" } }
local RightSlantEnd = { provider = "", hl = { fg = "bg", bg = "gray" } }

local VimMode = {
    init = function(self)
        self.mode = vim.fn.mode(1)
        self.mode_color = self.mode_colors[self.mode:sub(1, 1)]
    end,
    update = {
        "ModeChanged",
        pattern = "*:*",
        callback = vim.schedule_wrap(function()
            vim.cmd("redrawstatus")
        end),
    },
    static = {
        mode_names = {
            n = "NORMAL",
            no = "NORMAL",
            nov = "NORMAL",
            noV = "NORMAL",
            niI = "NORMAL",
            niR = "NORMAL",
            niV = "NORMAL",
            nt = "NORMAL",
            v = "VISUAL",
            vs = "VISUAL",
            V = "VISUAL",
            Vs = "VISUAL",
            s = "SELECT",
            S = "SELECT",
            i = "INSERT",
            ic = "INSERT",
            ix = "INSERT",
            R = "REPLACE",
            Rc = "REPLACE",
            Rx = "REPLACE",
            Rv = "REPLACE",
            Rvc = "REPLACE",
            Rvx = "REPLACE",
            c = "COMMAND",
            cv = "Ex",
            t = "TERM",
        },
        mode_colors = {
            n = "purple",
            i = "green",
            v = "orange",
            V = "orange",
            c = "orange",
            s = "yellow",
            S = "yellow",
            r = "green",
            R = "green",
            t = "red",
        },
    },
    {
        provider = function(self)
            return " %2(" .. (self.mode_names[self.mode] or self.mode) .. "%) "
        end,
        hl = function(self)
            return { fg = "bg", bg = self.mode_color }
        end,
    },
    {
        provider = "",
        hl = function(self)
            return { fg = self.mode_color, bg = "bg" }
        end,
    },
}

local GitBranch = {
    condition = function()
        return vim.b.gitsigns_status_dict ~= nil
    end,
    init = function(self)
        -- gitsigns (lane C) publishes this; missing data degrades to "main".
        self.status_dict = vim.b.gitsigns_status_dict or {}
    end,
    LeftSlantStart,
    {
        provider = function(self)
            local head = self.status_dict.head
            return "  " .. ((head == nil or head == "") and "main" or head) .. " "
        end,
        hl = { fg = "gray", bg = "bg" },
    },
    LeftSlantEnd,
}

local FileBlock = {
    init = function(self)
        self.filename = vim.api.nvim_buf_get_name(0)
    end,
}

local FileName = {
    init = function(self)
        self.filename = vim.api.nvim_buf_get_name(0)
    end,
    provider = function(self)
        local filename = vim.fn.fnamemodify(self.filename, ":t")
        if filename == "" then
            return " [No Name] "
        end
        return " " .. filename .. " "
    end,
    hl = { fg = "gray", bg = "bg" },
}

local FileFlags = {
    {
        condition = function()
            return not vim.bo.modifiable or vim.bo.readonly
        end,
        provider = " ",
        hl = { fg = "gray" },
    },
}

local FileNameBlock = {
    FileBlock,
    LeftSlantStart,
    FileName,
    FileFlags,
    LeftSlantEnd,
}

local LspAttached = {
    condition = function()
        return #vim.lsp.get_clients({ bufnr = 0 }) > 0
    end,
    update = { "LspAttach", "LspDetach" },
    LeftSlantStart,
    {
        provider = "  ",
        hl = { fg = "gray", bg = "bg" },
    },
    LeftSlantEnd,
}

local FileIcon = {
    init = function(self)
        local filename = vim.api.nvim_buf_get_name(0)
        local extension = vim.fn.fnamemodify(filename, ":e")
        self.icon, self.icon_color =
            require("nvim-web-devicons").get_icon_color(filename, extension, { default = true })
    end,
    provider = function(self)
        return self.icon and (" " .. self.icon .. " ")
    end,
    hl = function(self)
        return { fg = self.icon_color or "gray", bg = "bg" }
    end,
}

local FileType = {
    provider = function()
        return string.lower(vim.bo.filetype) .. " "
    end,
    hl = { fg = "gray", bg = "bg" },
}

local FileTypeBlock = { FileBlock, RightSlantStart, FileIcon, FileType, RightSlantEnd }

local FileEncoding = {
    RightSlantStart,
    {
        provider = function()
            local enc = (vim.bo.fenc ~= "" and vim.bo.fenc) or vim.o.enc
            return " " .. enc .. " "
        end,
        hl = { fg = "gray", bg = "bg" },
    },
    RightSlantEnd,
}

local MacroRecording = {
    condition = function()
        return vim.fn.reg_recording() ~= ""
    end,
    update = { "RecordingEnter", "RecordingLeave" },
    {
        provider = "",
        hl = { fg = "blue", bg = "bg" },
    },
    {
        provider = function()
            return " " .. vim.fn.reg_recording() .. " "
        end,
        hl = { bg = "blue", fg = "bg" },
    },
    {
        provider = "",
        hl = { fg = "bg", bg = "blue" },
    },
}

local SearchResults = {
    condition = function()
        return vim.v.hlsearch ~= 0
    end,
    init = function(self)
        local ok, search = pcall(vim.fn.searchcount)
        if ok and search.total then
            self.search = search
        end
    end,
    {
        provider = "",
        hl = function()
            return { fg = require("heirline.utils").get_highlight("Substitute").bg, bg = "bg" }
        end,
    },
    {
        provider = function(self)
            local search = self.search
            if not search then
                return ""
            end
            return string.format(" %d/%d ", search.current, math.min(search.total, search.maxcount))
        end,
        hl = function()
            return { bg = require("heirline.utils").get_highlight("Substitute").bg, fg = "bg" }
        end,
    },
    {
        provider = "",
        hl = function()
            return { bg = require("heirline.utils").get_highlight("Substitute").bg, fg = "bg" }
        end,
    },
}

local Ruler = {
    {
        provider = "",
        hl = { fg = "gray", bg = "bg" },
    },
    {
        provider = " %P% /%2L ",
        hl = { fg = "bg", bg = "gray" },
        on_click = {
            callback = function()
                local line = vim.api.nvim_win_get_cursor(0)[1]
                local total_lines = vim.api.nvim_buf_line_count(0)
                if math.floor(line / total_lines) > 0.5 then
                    vim.cmd("normal! gg")
                else
                    vim.cmd("normal! G")
                end
            end,
            name = "sl_ruler_click",
        },
    },
}

local statusline = {
    static = {
        force_inactive_filetypes = {
            "^aerial$",
            "^alpha$",
            "^chatgpt$",
            "^frecency$",
            "^lazy$",
            "^lazyterm$",
            "^netrw$",
            "^TelescopePrompt$",
            "^undotree$",
        },
    },
    condition = function(self)
        return not require("heirline.conditions").buffer_matches({
            filetype = self.force_inactive_filetypes,
        })
    end,
    {
        VimMode,
        GitBranch,
        FileNameBlock,
        LspAttached,
        { provider = "%=" },
        FileTypeBlock,
        FileEncoding,
        MacroRecording,
        SearchResults,
        Ruler,
    },
}

--- Statuscolumn: signs, line numbers, folds and gitsigns.
local statuscolumn = {
    {
        condition = function()
            return not require("heirline.conditions").buffer_matches({
                buftype = { "nofile", "prompt", "help", "quickfix", "terminal" },
                filetype = { "alpha", "codecompanion", "harpoon", "oil", "lspinfo", "toggleterm" },
            })
        end,
        static = {
            -- gitsigns v2 draws signs as extmarks in these namespaces (no vim signs anymore).
            git_namespaces = {
                vim.api.nvim_create_namespace("gitsigns_signs_"),
                vim.api.nvim_create_namespace("gitsigns_signs_staged"),
            },
            sign_at = function(_, lnum)
                -- E158 fires when heirline evaluates before a real buffer exists.
                local ok, res = pcall(vim.fn.sign_getplaced, 0, { group = "*", lnum = lnum })
                if not ok then
                    return nil
                end
                local placed = res[1]
                if not placed then
                    return nil
                end
                for _, sign in ipairs(placed.signs) do
                    if sign.name and not sign.name:match("^GitSigns") then
                        local def = vim.fn.sign_getdefined(sign.name)[1]
                        return {
                            name = sign.name,
                            text = def and def.text or "  ",
                            hl = def and def.texthl or nil,
                        }
                    end
                end
                return nil
            end,
            resolve = function(self, name)
                for pattern, callback in pairs(self.handlers.Signs) do
                    if name:match(pattern) then
                        return vim.defer_fn(callback, 100)
                    end
                end
            end,
            handlers = {
                Signs = {
                    ["Diagnostic.*"] = function()
                        vim.diagnostic.open_float()
                    end,
                    ["LspLightBulb"] = function()
                        vim.lsp.buf.code_action()
                    end,
                },
                Fold = function(args)
                    local line = args.mousepos.line
                    if vim.fn.foldlevel(line) <= vim.fn.foldlevel(line - 1) then
                        return
                    end
                    local action = vim.fn.foldclosed(line) == -1 and "close" or "open"
                    vim.cmd.execute("'" .. line .. "fold" .. action .. "'")
                end,
            },
        },
        init = function(self)
            self.sign = self.sign_at(vim.v.lnum)
        end,
        {
            provider = function(self)
                return self.sign and self.sign.text or "  "
            end,
            hl = function(self)
                return self.sign and self.sign.hl or nil
            end,
            on_click = {
                name = "sc_sign_click",
                update = true,
                callback = function(self)
                    local mousepos = vim.fn.getmousepos()
                    vim.api.nvim_set_current_win(mousepos.winid)
                    vim.api.nvim_win_set_cursor(0, { mousepos.line, 0 })
                    local sign = self.sign_at(mousepos.line)
                    if sign then
                        self:resolve(sign.name)
                    end
                end,
            },
        },
        { provider = "%=" },
        {
            provider = "%=%4{v:virtnum ? '' : &nu ? (&rnu && v:relnum ? v:relnum : v:lnum) . ' ' : ''}",
        },
        {
            init = function(self)
                self.can_fold = vim.fn.foldlevel(vim.v.lnum) > vim.fn.foldlevel(vim.v.lnum - 1)
            end,
            {
                condition = function(self)
                    return vim.v.virtnum == 0 and self.can_fold
                end,
                provider = "%C",
            },
            {
                condition = function(self)
                    return not self.can_fold
                end,
                provider = " ",
                hl = "HeirlineStatusColumn",
            },
            on_click = {
                name = "sc_fold_click",
                callback = function(self, ...)
                    local mousepos = vim.fn.getmousepos()
                    vim.api.nvim_set_current_win(mousepos.winid)
                    vim.api.nvim_win_set_cursor(0, { mousepos.line, 0 })
                    self.handlers.Fold({ mousepos = mousepos })
                end,
            },
        },
        {
            {
                init = function(self)
                    self.git_hl = nil
                    for _, ns in ipairs(self.git_namespaces) do
                        local ok, marks = pcall(
                            vim.api.nvim_buf_get_extmarks,
                            0,
                            ns,
                            { vim.v.lnum - 1, 0 },
                            { vim.v.lnum - 1, -1 },
                            { limit = 1, details = true }
                        )
                        if ok and marks[1] then
                            self.git_hl = marks[1][4].sign_hl_group
                            break
                        end
                    end
                end,
                {
                    provider = "│",
                    hl = function(self)
                        return self.git_hl or { fg = "bg" }
                    end,
                    on_click = {
                        name = "sc_gitsigns_click",
                        callback = function()
                            vim.defer_fn(function()
                                require("gitsigns").blame_line({ full = true })
                            end, 100)
                        end,
                    },
                },
            },
        },
    },
}

return {
    setup = function()
        require("heirline").setup({
            statusline = statusline,
            statuscolumn = statuscolumn,
        })
    end,
}
