return {
    desc = "Send text to the task once it has started",
    editable = false,
    serializable = true,
    params = {
        send_on_open = {
            type = "string",
            desc = "What text to send to task once it has started",
            default = nil,
            optional = true,
        },
    },
    constructor = function(params)
        return {
            on_start = function(_, task)
                -- v2 jobstart strategies expose `job_id` (a channel id); terminal strategies are gone.
                local chan = task.strategy and task.strategy.job_id
                if params.send_on_open and chan then
                    vim.fn.chansend(chan, params.send_on_open)
                end
            end,
        }
    end,
}
