return {
    setup = function()
        require("harpoon"):setup({
            settings = {
                save_on_toggle = true,
                sync_on_ui_close = true,
                mark_branch = true,
            },
        })
    end,
}
