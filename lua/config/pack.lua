-- Lazy plugin engine on top of native vim.pack (Nvim 0.12): one deferred
-- vim.pack.add() installs every plugin without touching 'runtimepath', then
-- :packadd and per-spec triggers load on demand. Replaces lazy.nvim.
local M = {}

local api = vim.api
local uv = vim.uv

local state = {
    configured = false,
    debug = false,
    colorscheme = nil,
    colors_done = false,
    verylazy_done = false,
    specs = {},
    by_name = {},
    by_src = {},
    loaded = {},
    loading = {},
    order = {},
    deferred = {},
    triggers = {},
    timings = {},
    setup_ms = 0,
}

local function notify(msg, level)
    vim.notify("pack: " .. msg, level or vim.log.levels.INFO)
end

local function debug(msg)
    if state.debug then
        notify(msg, vim.log.levels.DEBUG)
    end
end

local function elapsed_ms(t0)
    return (uv.hrtime() - t0) / 1e6
end

-- Specs ----------------------------------------------------------------------

local function as_list(x)
    if x == nil then
        return {}
    end
    return type(x) == "table" and x or { x }
end

local function normalize(spec)
    if type(spec) == "string" then
        spec = { src = spec }
    end
    if type(spec) ~= "table" or type(spec.src) ~= "string" then
        error("spec needs a src string", 0)
    end
    spec = vim.deepcopy(spec)
    -- vim.pack clones whatever `src` holds, so it must be a git URL; specs use
    -- the shorter "owner/repo" shorthand.
    if not spec.src:match("^%a[%w+.-]*://") and not spec.src:match("^git@") then
        spec.src = "https://github.com/" .. spec.src
    end
    spec.name = spec.name or spec.src:gsub("%.git$", ""):match("[^/]+$")
    spec.priority = spec.priority or 50
    return spec
end

local function is_lazy(spec)
    return spec.event ~= nil or spec.keys ~= nil or spec.ft ~= nil or spec.cmd ~= nil
end

-- Config ---------------------------------------------------------------------

-- Default config: require the spec's module and call its setup(). Targets
-- like "img-clip.nvim" are retried without the ".nvim" suffix.
local function module_setup(name, opts)
    local names = { name }
    if name:sub(-5) == ".nvim" then
        names[2] = name:sub(1, -6)
    end
    local err = "unknown module"
    for _, mod_name in ipairs(names) do
        local ok, mod = pcall(require, mod_name)
        if ok then
            if type(mod) == "table" and type(mod.setup) == "function" then
                mod.setup(opts)
            end
            return
        end
        err = mod
    end
    error(err, 0)
end

local function configure(spec)
    local ok, err = pcall(function()
        local opts = spec.opts
        if type(opts) == "function" then
            opts = opts(spec)
        end
        if spec.config then
            spec.config(spec, opts)
        elseif type(opts) == "table" then
            module_setup(spec.name, opts)
        end
    end)
    if not ok then
        notify(("config failed for %s: %s"):format(spec.name, err), vim.log.levels.WARN)
    end
    return ok
end

local function maybe_colorscheme(spec)
    if not state.colorscheme or state.colors_done then
        return
    end
    if spec.name ~= state.colorscheme then
        return
    end
    state.colors_done = true
    local ok, err = pcall(vim.cmd.colorscheme, state.colorscheme)
    if not ok then
        debug(("colorscheme %s failed: %s"):format(state.colorscheme, err))
    end
end

-- Triggers -------------------------------------------------------------------

local function add_cleanup(name, fn)
    state.triggers[name] = state.triggers[name] or {}
    table.insert(state.triggers[name], fn)
end

-- Placeholder mappings/commands/autocmds are removed before :packadd, so a
-- plugin can install its real trigger of the same name without being deleted.
local function run_cleanups(name)
    local list = state.triggers[name]
    if not list then
        return
    end
    state.triggers[name] = nil
    for _, fn in ipairs(list) do
        pcall(fn)
    end
end

local load

local function on_event(spec, event)
    local name, pattern = event, "*"
    local ev, pat = event:match("^(%S+)%s+(.+)$")
    if ev then
        name, pattern = ev, pat
    end
    if name == "VeryLazy" then
        name, pattern = "User", "VeryLazy"
    end
    local id = api.nvim_create_autocmd(name, {
        pattern = pattern,
        once = true,
        callback = function()
            load(spec)
        end,
    })
    add_cleanup(spec.name, function()
        pcall(api.nvim_del_autocmd, id)
    end)
end

local function on_key(spec, key)
    local lhs = key[1] or key.lhs
    local rhs = key[2] or key.rhs
    local mode = key[3] or key.mode or "n"
    local desc = key[4] or key.desc
    vim.keymap.set(mode, lhs, function()
        if not load(spec) then
            return
        end
        if type(rhs) == "function" then
            rhs()
        elseif type(rhs) == "string" then
            api.nvim_feedkeys(vim.keycode(rhs), "mt", false)
        else
            api.nvim_input(lhs)
        end
    end, { desc = desc, silent = true, nowait = true })
    -- Only load-only placeholders are removed; a mapping with its own rhs is
    -- the binding the plugin has no way to recreate (lazy.nvim keeps those too).
    if rhs == nil then
        add_cleanup(spec.name, function()
            pcall(vim.keymap.del, mode, lhs)
        end)
    end
end

local function on_ft(spec, ft)
    local id = api.nvim_create_autocmd("FileType", {
        pattern = ft,
        once = true,
        callback = function()
            load(spec)
        end,
    })
    add_cleanup(spec.name, function()
        pcall(api.nvim_del_autocmd, id)
    end)
end

local function on_cmd(spec, name)
    api.nvim_create_user_command(name, function(o)
        if not load(spec) then
            return
        end
        -- shortcut: args split on whitespace (quoted filenames with spaces
        -- are not preserved); fine for this config's own commands.
        local cmd = {
            cmd = name,
            args = o.args ~= "" and vim.split(o.args, "%s+", { trimempty = true }) or {},
            bang = o.bang,
        }
        if o.range == 1 then
            cmd.range = { o.line1 }
        elseif o.range == 2 then
            cmd.range = { o.line1, o.line2 }
        end
        if o.mods ~= "" then
            cmd.mods = o.smods
        end
        local ok, err = pcall(api.nvim_cmd, cmd, {})
        if not ok then
            notify(("command %s failed: %s"):format(name, err), vim.log.levels.WARN)
        end
    end, { range = true, bang = true, nargs = "*", complete = "file" })
    add_cleanup(spec.name, function()
        pcall(api.nvim_del_user_command, name)
    end)
end

local function register_triggers(spec)
    for _, event in ipairs(as_list(spec.event)) do
        on_event(spec, event)
    end
    for _, key in ipairs(as_list(spec.keys)) do
        on_key(spec, key)
    end
    for _, ft in ipairs(as_list(spec.ft)) do
        on_ft(spec, ft)
    end
    for _, name in ipairs(as_list(spec.cmd)) do
        on_cmd(spec, name)
    end
end

-- Loading --------------------------------------------------------------------

load = function(spec)
    if type(spec) == "string" then
        spec = state.by_name[spec] or state.by_src[spec]
    end
    if not spec then
        return false
    end
    if state.loaded[spec.name] then
        return true
    end
    if state.loading[spec.name] then
        return false
    end

    state.loading[spec.name] = true
    for _, dep in ipairs(as_list(spec.dependencies)) do
        local dep_spec = state.by_name[dep] or state.by_src[dep]
        if not dep_spec then
            local dep_name = dep:gsub("%.git$", ""):match("[^/]+$")
            dep_spec = state.by_name[dep_name]
        end
        if dep_spec then
            load(dep_spec)
        else
            notify(("unknown dependency %q for %s"):format(dep, spec.name), vim.log.levels.WARN)
        end
    end
    state.loading[spec.name] = nil

    run_cleanups(spec.name)
    local ok, err = pcall(vim.cmd.packadd, { spec.name, magic = { file = false } })
    if not ok then
        notify(("packadd failed for %s: %s"):format(spec.name, err), vim.log.levels.WARN)
        return false
    end
    state.loaded[spec.name] = true

    local t0 = uv.hrtime()
    if spec.defer and not state.verylazy_done then
        state.deferred[#state.deferred + 1] = spec
    else
        configure(spec)
    end
    maybe_colorscheme(spec)
    state.order[#state.order + 1] = { name = spec.name, ms = elapsed_ms(t0) }
    return true
end

-- Builds ---------------------------------------------------------------------

local function run_build(spec, path)
    local function fail(msg)
        vim.schedule(function()
            notify(("build failed for %s: %s"):format(spec.name, msg), vim.log.levels.WARN)
        end)
    end

    local build = spec.build
    if type(build) == "function" then
        local ok, err = pcall(build, path)
        if not ok then
            fail(err)
        end
    elseif type(build) == "table" then
        vim.system(build, { cwd = path, text = true }, function(out)
            if out.code ~= 0 then
                fail(out.stderr or out.stdout or ("exit " .. out.code))
            end
        end)
    elseif type(build) == "string" and build:sub(1, 1) == ":" then
        local ok, err = pcall(vim.cmd, build)
        if not ok then
            fail(err)
        end
    elseif type(build) == "string" then
        vim.system({ "sh", "-c", build }, { cwd = path, text = true }, function(out)
            if out.code ~= 0 then
                fail(out.stderr or out.stdout or ("exit " .. out.code))
            end
        end)
    end
end

-- Commands / events ----------------------------------------------------------

local function register_commands()
    api.nvim_create_user_command("Pack", function(o)
        vim.pack.update(#o.fargs > 0 and o.fargs or nil)
    end, { nargs = "*", desc = "Update plugins (vim.pack review buffer)" })

    api.nvim_create_user_command("PackReport", function()
        print(table.concat(M.report_lines(), "\n"))
    end, { desc = "Show plugin load order and timing" })

    api.nvim_create_user_command("PackClean", function()
        local unused = {}
        for _, p in ipairs(vim.pack.get(nil, { info = false })) do
            if not p.active then
                unused[#unused + 1] = p.spec.name
            end
        end
        if #unused == 0 then
            notify("no unused plugins to clean")
            return
        end
        local msg = "Delete unused plugins:\n\n" .. table.concat(unused, "\n") .. "\n"
        if vim.fn.confirm(msg, "&Yes\n&No", 2) ~= 1 then
            return
        end
        local ok, err = pcall(vim.pack.del, unused)
        if ok then
            notify("deleted " .. table.concat(unused, ", "))
        else
            notify("clean failed: " .. tostring(err), vim.log.levels.WARN)
        end
    end, { desc = "Delete installed plugins not in use" })
end

M.report_lines = function()
    local lines = {
        ("PackReport: %d specs, loaded %d, setup %.1f ms"):format(#state.specs, #state.order, state.setup_ms),
    }
    if state.debug then
        local phases = {}
        for _, phase in ipairs({ "init", "add", "immediate", "deferred" }) do
            if state.timings[phase] then
                phases[#phases + 1] = ("%s %.1f ms"):format(phase, state.timings[phase])
            end
        end
        if #phases > 0 then
            lines[#lines + 1] = "  phases: " .. table.concat(phases, ", ")
        end
    end
    for i, entry in ipairs(state.order) do
        lines[#lines + 1] = ("  %2d. %-24s %6.2f ms"):format(i, entry.name, entry.ms)
    end
    local lazy = {}
    for _, spec in ipairs(state.specs) do
        if not state.loaded[spec.name] then
            lazy[#lazy + 1] = spec.name
        end
    end
    if #lazy > 0 then
        lines[#lines + 1] = "  lazy: " .. table.concat(lazy, ", ")
    end
    return lines
end

-- Setup ----------------------------------------------------------------------

M.setup = function(opts)
    if state.configured then
        debug("setup already ran")
        return
    end
    state.configured = true
    opts = opts or {}
    state.debug = opts.debug or false
    state.colorscheme = opts.colorscheme
    local setup_t0 = uv.hrtime()

    for _, raw in ipairs(opts.specs or {}) do
        local ok, spec = pcall(normalize, raw)
        if not ok then
            notify("invalid spec: " .. tostring(spec), vim.log.levels.WARN)
        elseif state.by_name[spec.name] then
            notify(("duplicate spec %s ignored"):format(spec.name), vim.log.levels.WARN)
        else
            state.specs[#state.specs + 1] = spec
            state.by_name[spec.name] = spec
            state.by_src[spec.src] = spec
        end
    end

    local t = uv.hrtime()
    for _, spec in ipairs(state.specs) do
        if spec.init then
            local ok, err = pcall(spec.init, spec)
            if not ok then
                notify(("init failed for %s: %s"):format(spec.name, err), vim.log.levels.WARN)
            end
        end
    end
    state.timings.init = elapsed_ms(t)

    register_commands()

    -- Hook must exist before add(), which fires PackChanged for fresh installs.
    api.nvim_create_autocmd("PackChanged", {
        callback = function(ev)
            local kind = ev.data.kind
            if kind ~= "install" and kind ~= "update" then
                return
            end
            local name = ev.data.spec and ev.data.spec.name
            local spec = name and state.by_name[name]
            if spec and spec.build then
                run_build(spec, ev.data.path)
            end
        end,
    })

    api.nvim_create_autocmd("VimEnter", {
        once = true,
        callback = function()
            vim.schedule(function()
                local t0 = uv.hrtime()
                api.nvim_exec_autocmds("User", { pattern = "VeryLazy" })
                state.verylazy_done = true
                local queue = state.deferred
                state.deferred = {}
                for _, spec in ipairs(queue) do
                    configure(spec)
                end
                state.timings.deferred = elapsed_ms(t0)
            end)
        end,
    })

    t = uv.hrtime()
    local srcs = {}
    for _, spec in ipairs(state.specs) do
        srcs[#srcs + 1] = { src = spec.src, name = spec.name, version = spec.version }
    end
    -- A no-op `load` keeps plugins off 'runtimepath' until a trigger runs
    -- :packadd. `load = false` (:packadd!) rtp's them during init.lua, and the
    -- startup plugin-loading phase would then source plugin/ files anyway.
    local ok, err = pcall(vim.pack.add, srcs, { load = function() end, confirm = false })
    state.timings.add = elapsed_ms(t)
    if not ok then
        notify(("vim.pack.add failed: %s"):format(err), vim.log.levels.WARN)
    end

    t = uv.hrtime()
    local immediate = {}
    for _, spec in ipairs(state.specs) do
        if is_lazy(spec) then
            register_triggers(spec)
        else
            immediate[#immediate + 1] = spec
        end
    end
    local keyed = {}
    for i, spec in ipairs(immediate) do
        keyed[i] = { spec = spec, i = i }
    end
    table.sort(keyed, function(a, b)
        if a.spec.priority == b.spec.priority then
            return a.i < b.i
        end
        return a.spec.priority < b.spec.priority
    end)
    for _, entry in ipairs(keyed) do
        load(entry.spec)
    end
    state.timings.immediate = elapsed_ms(t)

    state.setup_ms = elapsed_ms(setup_t0)
end

return M
