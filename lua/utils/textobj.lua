-- Native treesitter textobjects — zero plugins.
-- af/if around/inside a function, ac/ic around/inside a class-ish node.
-- Works by walking ancestors to the first node whose type matches the
-- scope pattern, which keeps it language-agnostic on treesitter main.
local M = {}

local PATTERNS = {
    ["function"] = { "function", "func", "method", "lambda" },
    class = { "class", "struct", "interface", "enum", "type_spec" },
}

local function scope_node(kind)
    -- Buffers without a parser throw; the maps must no-op instead.
    local ok, parser = pcall(vim.treesitter.get_parser, 0)
    if not ok or not parser then
        return nil
    end
    -- get_node does not force a parse on 0.12; unparsed buffers yield nil.
    if not pcall(parser.parse, parser) then
        return nil
    end
    local node = vim.treesitter.get_node()
    while node do
        local t = node:type()
        local skip = kind == "function"
            and (t:find("call", 1, true) or t:find("literal", 1, true))
        if not skip then
            for _, p in ipairs(PATTERNS[kind]) do
                if t:find(p, 1, true) then
                    return node
                end
            end
        end
        node = node:parent()
    end
    return nil
end

-- The "inner" region is the largest named child whose range differs from
-- the node's own range — the body block for most grammars.
local function inner_range(node)
    local best
    for child in node:iter_children() do
        if child:named() and child:byte_length() > 0 then
            if not best or child:byte_length() > best:byte_length() then
                best = child
            end
        end
    end
    if best and best:byte_length() < node:byte_length() then
        return best:range()
    end
    return node:range()
end

M.select = function(kind, inner)
    local node = scope_node(kind)
    if not node then
        return
    end
    local sr, sc, er, ec
    if inner then
        sr, sc, er, ec = inner_range(node)
    else
        sr, sc, er, ec = node:range()
    end
    -- From visual mode, leave it first so `v` anchors at our start cursor.
    local mode = vim.fn.mode()
    if mode == "v" or mode == "V" or mode == "\22" then
        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
    end
    -- treesitter end col 0 = the node ends with the previous line's newline.
    if ec == 0 then
        er = er - 1
        if er < 0 then
            return
        end
        local last = vim.api.nvim_buf_get_lines(0, er, er + 1, false)[1] or ""
        ec = math.max(#last, 1)
    end
    -- end_col/row are exclusive in the treesitter API, exclusive in nvim too.
    vim.api.nvim_win_set_cursor(0, { sr + 1, sc })
    vim.cmd("normal! v")
    vim.api.nvim_win_set_cursor(0, { er + 1, math.max(ec - 1, 0) })
end

return M
