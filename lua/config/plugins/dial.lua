return {
    setup = function()
        local dial = require("dial.map")
        local augend = require("dial.augend")

        require("dial.config").augends:register_group({
            default = {
                augend.constant.new({ elements = { "and", "or" }, word = true, cyclic = true }),
                augend.constant.new({ elements = { "&&", "||" }, word = false, cyclic = true }),
                augend.constant.new({ elements = { "True", "False" }, word = true, cyclic = true }),
                augend.date.alias["%Y-%m-%d"],
                augend.date.alias["%Y/%m/%d"],
                augend.date.alias["%m/%d"],
                augend.date.alias["%H:%M:%S"],
                augend.date.alias["%H:%M"],
                augend.constant.alias.bool,
                augend.constant.alias.alpha,
                augend.constant.alias.Alpha,
                augend.paren.alias.quote,
                augend.paren.alias.brackets,
            },
        })

        -- g-prefix keeps <C-a>/<C-x> free for the OpenCode keymaps (ai.lua).
        local map = vim.keymap.set
        map("n", "g<C-a>", dial.inc_normal(), { desc = "Increment" })
        map("n", "g<C-x>", dial.dec_normal(), { desc = "Decrement" })
        map("v", "g<C-a>", dial.inc_gvisual(), { desc = "Increment sequentially" })
        map("v", "g<C-x>", dial.dec_gvisual(), { desc = "Decrement sequentially" })
    end,
}
