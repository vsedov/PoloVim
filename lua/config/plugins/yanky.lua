return {
    opts = {
        ring = {
            history_length = 100000,
            storage = "sqlite",
            sync_with_numbered_registers = true,
            cancel_event = "update",
        },
        system_clipboard = { sync_with_ring = true },
        highlight = { on_put = true, on_yank = true, timer = 200 },
        preserve_cursor_position = { enabled = true },
    },
}
