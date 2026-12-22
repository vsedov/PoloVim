-- Harpoon 2: pinned files per project (user preference over native marks).
local function list()
    return require("harpoon"):list()
end
return {
    {
        src = "ThePrimeagen/harpoon",
        version = "harpoon2",
        dependencies = { "nvim-lua/plenary.nvim" },
        keys = {
            {
                "<leader>ha",
                function()
                    list():add()
                end,
                desc = "Harpoon add file",
            },
            {
                "<leader>hh",
                function()
                    require("harpoon").ui:toggle_quick_menu(list())
                end,
                desc = "Harpoon menu",
            },
            {
                "<leader>h1",
                function()
                    list():select(1)
                end,
                desc = "Harpoon file 1",
            },
            {
                "<leader>h2",
                function()
                    list():select(2)
                end,
                desc = "Harpoon file 2",
            },
            {
                "<leader>h3",
                function()
                    list():select(3)
                end,
                desc = "Harpoon file 3",
            },
            {
                "<leader>h4",
                function()
                    list():select(4)
                end,
                desc = "Harpoon file 4",
            },
            {
                "<leader>hn",
                function()
                    list():next()
                end,
                desc = "Harpoon next file",
            },
            {
                "<leader>hp",
                function()
                    list():prev()
                end,
                desc = "Harpoon previous file",
            },
        },
        config = function(_, opts)
            require("config.plugins.harpoon").setup(opts)
        end,
    },
}
