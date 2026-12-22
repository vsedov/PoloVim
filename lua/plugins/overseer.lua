-- overseer v2: no terminal/toggleterm strategies remain, and no setup call is required.
-- Templates under lua/overseer/template/user are auto-discovered from the default template dir.
return {
    {
        src = "stevearc/overseer.nvim",
        cmd = {
            "OverseerRun",
            "OverseerToggle",
            "OverseerOpen",
            "OverseerClose",
            "OverseerTaskAction",
            "OverseerShell",
        },
        keys = {
            { "<leader>rr", "<cmd>OverseerRun<cr>", desc = "Run task" },
            { "<leader>ra", "<cmd>OverseerTaskAction<cr>", desc = "Task actions" },
            { "<leader>ro", "<cmd>OverseerToggle<cr>", desc = "Toggle task list" },
            { "<leader>rs", "<cmd>OverseerShell<cr>", desc = "Run shell command" },
            {
                "<leader>rw",
                function()
                    local tasks = require("overseer").list_tasks({
                        sort = function(a, b)
                            return a.id > b.id
                        end,
                    })
                    if vim.tbl_isempty(tasks) then
                        vim.notify("No tasks found", vim.log.levels.WARN)
                    else
                        require("overseer").run_action(tasks[1], "restart")
                    end
                end,
                desc = "Restart last task",
            },
        },
        opts = {
            dap = false,
            template_timeout_ms = 5000,
            template_cache_threshold_ms = 0,
            task_list = { separator = string.rep("─", 80) },
        },
    },
}
