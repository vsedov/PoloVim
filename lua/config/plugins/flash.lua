return {
    opts = {
        labels = "sfnjklhodwembuyvrgtcxzSFNJKLHODWEMBUYVRGTCXZ/?.,;#",
        search = {
            multi_window = true,
            wrap = true,
            mode = "search",
            incremental = true,
        },
        jump = {
            jumplist = true,
            pos = "start",
            history = true,
            register = true,
            nohlsearch = true,
            autojump = true,
        },
        label = {
            uppercase = true,
            current = true,
            after = true,
            before = false,
            style = "overlay",
            reuse = "all",
            distance = true,
        },
        modes = {
            search = { label = { min_pattern_length = 3 } },
            char = { enabled = false, keys = { "f", "F", "t", "T" } },
            treesitter = {
                labels = "sfnjklhodwembuyvrgtcxzsfnjklhodwembuyvrgtcxz/?.,;#",
                search = { multi_window = false, wrap = true, incremental = false, max_length = 0 },
            },
        },
        highlight = { backdrop = true, matches = true },
    },
}
