-- Moved from template/user: this is a component definition, and v2 would reject it as a template.
-- Nothing attaches it by default; add { "user.track_history" } to a task to use it.
return {
    desc = "Track files in a history so that the most recent can be restarted",
    constructor = function()
        local tasks = {}
        local history = {}
        local function register(task)
            tasks[task.id] = task
            table.insert(history, task.id)
        end
        local function unregister(task_id)
            tasks[task_id] = nil
            if history[#history] == task_id then
                history[#history] = nil
            end
        end
        return {
            on_start = function(_, task)
                register(task)
            end,
            on_dispose = function(_, task)
                unregister(task.id)
            end,
        }
    end,
}
