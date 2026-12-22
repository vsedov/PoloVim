-- Native case conversion: replaces text-case.nvim.
-- Normal mode uses a ga-prefixed operator, visual mode converts the
-- selection; words split on _ - . / whitespace and camel/acronym boundaries.
local M = {}

local function split_words(str)
    str = str:gsub("[_%s%-%./]+", " ") -- existing separators
    str = str:gsub("(%u)(%u%l)", "%1 %2") -- acronym boundary: XMLHttp -> XML Http
    str = str:gsub("([%l%d])(%u)", "%1 %2") -- camel boundary: fooBar -> foo Bar
    local out = {}
    for word in str:gmatch("%S+") do
        out[#out + 1] = word
    end
    return out
end

local function capitalize(word)
    return word:sub(1, 1):upper() .. word:sub(2):lower()
end

local converters = {
    upper = function(ws)
        return table.concat(ws, " "):upper()
    end,
    lower = function(ws)
        return table.concat(ws, " "):lower()
    end,
    title = function(ws)
        local out = {}
        for i, w in ipairs(ws) do
            out[i] = capitalize(w)
        end
        return table.concat(out, " ")
    end,
    snake = function(ws)
        return table.concat(ws, "_"):lower()
    end,
    camel = function(ws)
        local out = { ws[1]:lower() }
        for i = 2, #ws do
            out[i] = capitalize(ws[i])
        end
        return table.concat(out)
    end,
    pascal = function(ws)
        local out = {}
        for i, w in ipairs(ws) do
            out[i] = capitalize(w)
        end
        return table.concat(out)
    end,
    kebab = function(ws)
        return table.concat(ws, "-"):lower()
    end,
    constant = function(ws)
        return table.concat(ws, "_"):upper()
    end,
    dot = function(ws)
        return table.concat(ws, "."):lower()
    end,
}

M.convert_string = function(str, target)
    local ws = split_words(str)
    if #ws == 0 then
        return str
    end
    return converters[target](ws)
end

-- Convert the text between the '[ and '] marks; mode is the operatorfunc
-- type ("line"/"char") or "x" for a visual selection.
M.convert = function(mode, target)
    local _, ls, cs = unpack(vim.fn.getpos("'["))
    local _, le, ce = unpack(vim.fn.getpos("']"))
    if ls == 0 or le == 0 then
        return
    end
    local lines = vim.api.nvim_buf_get_lines(0, ls - 1, le, false)
    if #lines == 0 then
        return
    end
    local prefix, suffix = "", ""
    if mode ~= "line" then
        prefix = lines[1]:sub(1, cs - 1)
        suffix = lines[#lines]:sub(ce + 1)
        lines[#lines] = lines[#lines]:sub(1, ce)
        lines[1] = lines[1]:sub(cs)
    end
    local converted = M.convert_string(table.concat(lines, " "), target)
    vim.api.nvim_buf_set_lines(0, ls - 1, le, false, { prefix .. converted .. suffix })
end

-- Visual-mode entry: the x-maps <esc> first, so '< '> are fresh; run the
-- conversion through the operator marks.
M.convert_selection = function(target)
    vim.fn.setpos("'[", vim.fn.getpos("'<"))
    vim.fn.setpos("']", vim.fn.getpos("'>"))
    M.convert("x", target)
end

-- Conversion target stashed between the expr map and the g@ callback.
local pending_target = nil

M.operatorfunc = function(mode)
    local target = pending_target
    pending_target = nil
    if target then
        M.convert(mode, target)
    end
end

M.operatorprep = function(target)
    pending_target = target
    -- operatorfunc is a global option; vim.bo rejects it on 0.12.
    vim.go.operatorfunc = "v:lua.require'utils.case'.operatorfunc"
    return "g@"
end

return M
