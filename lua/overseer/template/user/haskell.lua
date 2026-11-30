return {
    generator = function(_, cb)
        -- haskell-tools is not part of this config; hide the REPL task without it.
        if not pcall(require, "haskell-tools") then
            cb({})
            return
        end
        cb({
            {
                name = "Open " .. vim.fn.expand("%:t:r") .. " REPL",
                builder = function()
                    local cmd = require("haskell-tools").repl.mk_repl_cmd(vim.api.nvim_buf_get_name(0))
                    return {
                        name = vim.fn.expand("%:t:r") .. " REPL",
                        cmd = cmd,
                        components = { "default", "unique" },
                    }
                end,
                condition = {
                    filetype = "haskell",
                },
                priority = 61,
            },
        })
    end,
}
