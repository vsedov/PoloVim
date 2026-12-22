-- Example submodes on utils.submode: a window-resize layer and a scroll
-- layer. The transient keys only exist while the submode is active.
local submode = require("utils.submode")

vim.keymap.set("n", "<leader>R", function()
    submode.enter("Window size", { timeout = 8000 }, {
        h = { rhs = ":vertical resize -2<CR>", desc = "shrink" },
        l = { rhs = ":vertical resize +2<CR>", desc = "grow" },
        j = { rhs = ":resize -2<CR>", desc = "down" },
        k = { rhs = ":resize +2<CR>", desc = "up" },
        ["+"] = { rhs = ":resize +2<CR>:vertical resize +2<CR>", desc = "bigger" },
        ["-"] = { rhs = ":resize -2<CR>:vertical resize -2<CR>", desc = "smaller" },
        q = {
            rhs = function()
                submode.exit()
            end,
            desc = "exit",
        },
    })
end, { desc = "Window resize submode" })

vim.keymap.set("n", "<leader>S", function()
    submode.enter("Scroll", { timeout = 8000 }, {
        d = { rhs = "<C-d>", desc = "half down" },
        u = { rhs = "<C-u>", desc = "half up" },
        j = { rhs = "<C-e>", desc = "line down" },
        k = { rhs = "<C-y>", desc = "line up" },
        G = {
            rhs = function()
                vim.cmd("normal! G")
            end,
            desc = "bottom",
        },
        gg = {
            rhs = function()
                vim.cmd("normal! gg")
            end,
            desc = "top",
        },
        q = {
            rhs = function()
                submode.exit()
            end,
            desc = "exit",
        },
    })
end, { desc = "Scroll submode" })
