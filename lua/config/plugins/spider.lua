return {
    opts = {
        skipInsignificantPunctuation = false,
        subwordMovement = true,
        consistentOperatorPending = false,
    },
    setup = function(opts)
        require("spider").setup(opts)
        for _, motion in ipairs({ "w", "e", "b", "ge" }) do
            vim.keymap.set({ "n", "o", "x" }, motion, function()
                require("spider").motion(motion)
            end, { desc = "Spider " .. motion })
        end
    end,
}
