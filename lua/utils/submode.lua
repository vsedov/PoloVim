-- Hydra-style submode engine: a temporary layer of normal-mode mappings with
-- a one-line hint and optional timeout and count support. Core APIs only.
-- enter() swaps the mappings in; exit() restores the previous state exactly.
local M = {}

local state = nil

-- on_key reports a fired Lua-callback mapping as this synthetic key.
local MARKER = "\128\253"

local function clear_hint()
    vim.api.nvim_echo({ { "" } }, false, {})
end

M.active = function()
    return state and state.name or nil
end

-- Submode name for statusline integrations (nil when inactive).
M.current = function()
    return vim.g.user_submode or nil
end

M.exit = function()
    local s = state
    if not s then
        return
    end
    state = nil
    vim.g.user_submode = nil

    pcall(vim.on_key, nil, s.ns)
    if s.aug then
        pcall(vim.api.nvim_del_autocmd, s.aug)
    end
    if s.timer then
        s.timer:stop()
        if not s.timer:is_closing() then
            s.timer:close()
        end
    end

    for _, lhs in ipairs(s.order) do
        pcall(vim.api.nvim_del_keymap, "n", lhs)
        local orig = s.saved[lhs]
        if orig then
            pcall(vim.api.nvim_set_keymap, "n", orig.lhs, orig.rhs or "", {
                callback = orig.callback,
                noremap = orig.noremap == 1,
                nowait = orig.nowait == 1,
                silent = orig.silent == 1,
                expr = orig.expr == 1,
                script = orig.script == 1,
                desc = orig.desc,
            })
        end
    end

    clear_hint()
    if s.opts.on_exit then
        s.opts.on_exit()
    end
end

M.enter = function(name, opts, keys)
    if state then
        M.exit()
    end
    opts = opts or {}
    keys = keys or {}
    name = name or "submode"
    vim.g.user_submode = name

    local items = {}
    local have = {}
    for lhs, v in pairs(keys) do
        local entry
        if type(v) == "table" then
            entry = { rhs = v.rhs, desc = v.desc }
        else
            entry = { rhs = v }
        end
        if type(entry.rhs) ~= "string" and type(entry.rhs) ~= "function" then
            error("submode: invalid rhs for " .. vim.inspect(lhs))
        end
        items[#items + 1] = { lhs = lhs, key = vim.keycode(lhs), entry = entry }
        have[vim.keycode(lhs)] = true
    end

    -- Exit keys are always present unless the caller mapped the key itself.
    for _, lhs in ipairs({ "<Esc>", "q", "<C-c>" }) do
        if not have[vim.keycode(lhs)] then
            items[#items + 1] = {
                lhs = lhs,
                key = vim.keycode(lhs),
                auto = true,
                entry = {
                    rhs = function()
                        M.exit()
                    end,
                    desc = "exit",
                },
            }
        end
    end

    table.sort(items, function(a, b)
        if a.auto ~= b.auto then
            return not a.auto
        end
        return a.lhs < b.lhs
    end)

    local existing = {}
    for _, km in ipairs(vim.api.nvim_get_keymap("n")) do
        existing[km.lhs] = km
        existing[vim.keycode(km.lhs)] = km
    end

    local s = {
        name = name,
        opts = opts,
        by_key = {},
        count = 0,
        pending = "",
        feed_depth = 0,
        exit_after_feed = false,
        saved = {},
        order = {},
        ns = vim.api.nvim_create_namespace("submode"),
    }
    state = s
    for _, item in ipairs(items) do
        s.by_key[item.key] = true
    end

    local restart = function()
        if state ~= s or not s.timer then
            return
        end
        s.timer:stop()
        s.timer:start(
            opts.timeout,
            0,
            vim.schedule_wrap(function()
                if state == s then
                    M.exit()
                end
            end)
        )
    end
    if opts.timeout then
        s.timer = vim.uv.new_timer()
    end

    for _, item in ipairs(items) do
        local lhs = item.lhs
        s.saved[lhs] = existing[lhs] or existing[item.key]
        s.order[#s.order + 1] = lhs
        vim.keymap.set("n", lhs, function()
            if state ~= s then
                return
            end
            s.pending = ""
            local count = s.count > 0 and s.count or vim.v.count
            s.count = 0
            if type(item.entry.rhs) == "function" then
                item.entry.rhs()
            else
                local cmd = item.entry.rhs
                if count > 0 then
                    cmd = tostring(count) .. cmd
                end
                -- Ignore the rhs keys in on_key while they are processed.
                s.feed_depth = s.feed_depth + 1
                s.exit_after_feed = false
                vim.api.nvim_feedkeys(vim.keycode(cmd), "mt", false)
                vim.schedule(function()
                    s.feed_depth = math.max(0, s.feed_depth - 1)
                    -- The rhs may have left normal mode after ModeChanged fired.
                    if s.feed_depth == 0 and state == s and (s.exit_after_feed or vim.fn.mode() ~= "n") then
                        M.exit()
                    end
                end)
            end
        end, { nowait = true, silent = true, desc = "submode: " .. name })
    end

    vim.on_key(function(key, typed)
        if state ~= s or s.feed_depth > 0 then
            return
        end
        -- A Lua-callback mapping fired; the pressed lhs was already accepted.
        if typed == "" and key:sub(1, 2) == MARKER then
            s.pending = ""
            return
        end
        local k = typed ~= "" and typed or key
        if k == "" then
            return
        end

        local pending = s.pending .. k
        local full = s.by_key[pending] ~= nil
        -- Bare digits are a count, not a foreign key.
        if not full and s.pending == "" and #k == 1 and k:match("%d") then
            s.count = s.count * 10 + tonumber(k)
            restart()
            return
        end
        if full then
            s.pending = ""
            restart()
            return
        end
        for lhs in pairs(s.by_key) do
            if #lhs > #pending and lhs:sub(1, #pending) == pending then
                s.pending = pending
                restart()
                return
            end
        end

        s.pending = ""
        local replay = s.opts.replay_foreign
        M.exit()
        if not replay then
            return ""
        end
    end, s.ns)

    s.aug = vim.api.nvim_create_autocmd("ModeChanged", {
        pattern = "n:*",
        callback = function(ev)
            if state ~= s then
                return
            end
            if s.feed_depth == 0 then
                M.exit()
                return
            end
            -- A mode change caused by our own rhs: remember insert/visual/
            -- terminal, but ignore the command line and operator-pending.
            local to = ev.match:match(":(.*)$")
            if to and to:sub(1, 1) ~= "c" and to:sub(1, 1) ~= "n" then
                s.exit_after_feed = true
            end
        end,
    })

    if opts.hint then
        vim.api.nvim_echo({ { opts.hint } }, false, {})
    else
        local parts = { name }
        for _, item in ipairs(items) do
            local hide = item.auto and (item.lhs == "<Esc>" or item.lhs == "<C-c>")
            if not hide then
                parts[#parts + 1] = "[" .. item.lhs .. "] " .. (item.entry.desc or item.lhs)
            end
        end
        vim.api.nvim_echo({ { table.concat(parts, " ") } }, false, {})
    end

    if opts.on_enter then
        opts.on_enter()
    end
    if s.timer then
        restart()
    end
end

return M
