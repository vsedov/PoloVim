-- Julia tasks. v2 rewrite: per-task predicates run inside the generator because
-- SearchCondition only supports `filetype` and `dir` now.
local constants = require("overseer.constants")
local files = require("overseer.files")
local TAG = constants.TAG

local function in_project(dir)
    return files.exists(vim.fs.joinpath(dir, "Project.toml"))
end

local function other_project_dir()
    for dir in vim.fs.parents(vim.api.nvim_buf_get_name(0)) do
        if files.exists(vim.fs.joinpath(dir, "Project.toml")) then
            return dir
        end
    end
end

return {
    generator = function(opts, cb)
        local dir = opts.dir or vim.fn.getcwd()
        local is_file = opts.filetype == "julia"
        local is_project = in_project(dir)
        if not is_file and not is_project then
            cb({})
            return
        end

        local project = vim.g.project or vim.fs.basename(dir)
        local other_project = other_project_dir()
        local other_name = other_project and vim.fs.basename(other_project) or ""
        local function exists(...)
            return files.exists(vim.fs.joinpath(dir, ...))
        end
        local has_test = is_project and exists("test")
        local has_benchmark = is_project and exists("benchmark")
        local has_docs = is_project and exists("docs")
        local has_build = is_project and exists("build")

        local julia_command = "julia --threads=auto "
        if exists("JuliaSysimage.so") then
            julia_command = julia_command .. "--sysimage JuliaSysimage.so "
        end

        local ret = {}
        local priority = 60
        local function pr()
            priority = priority + 1
            return priority
        end
        local function add(entry, available)
            if available then
                entry.priority = entry.priority or pr()
                table.insert(ret, entry)
            end
        end

        local repl_num = 0
        add({
            name = "Open Julia Repl",
            builder = function()
                repl_num = repl_num + 1
                return {
                    name = "Julia Repl " .. repl_num,
                    cmd = julia_command,
                    components = { "default" },
                }
            end,
        }, true)

        add({
            name = "Open Julia Repl in Project",
            builder = function()
                repl_num = repl_num + 1
                return {
                    name = project .. " Project Repl " .. repl_num,
                    cmd = julia_command .. "--project",
                    components = { "default" },
                }
            end,
        }, is_project)

        add({
            name = "Open Julia Repl in " .. other_name .. " Project",
            builder = function()
                repl_num = repl_num + 1
                return {
                    name = other_name .. " Project Repl " .. repl_num,
                    cmd = "julia --threads=auto --project=" .. other_project,
                    components = { "default" },
                }
            end,
        }, other_name ~= "" and other_name ~= project and other_name ~= ".")

        add({
            name = "Start Test Server",
            builder = function()
                return {
                    name = project .. " Test Server",
                    cmd = julia_command
                        .. [[--project -e 'using Revise, DaemonMode; print("Running test server"); serve(print_stack=true)']],
                    components = { "default", "unique", { "on_complete_restart", delay = 1000 } },
                    metadata = { run_on_open = true },
                }
            end,
        }, is_project)

        add({
            name = "Start documentation Server",
            builder = function()
                return {
                    name = project .. " Doc Server",
                    cmd = julia_command
                        .. [[--project=docs -E 'using Revise, ]]
                        .. project
                        .. [[, LiveServer; servedocs(
                            launch_browser=true;
                            literate=joinpath("docs","lit"),
                            include_dirs = ["src", "data"],
                        )']],
                    components = { "default", "unique", { "on_complete_restart", delay = 1000 } },
                    metadata = { run_on_open = true },
                }
            end,
        }, has_docs)

        local commands = {
            {
                name = "Build Documentation",
                task_name = project .. " Doc Build",
                cmd = "~/.config/nvim/filetype/julia/docBuild",
                available = is_project,
            },
            {
                name = "Open Built Documentation",
                cmd = "browser " .. vim.fn.expand("%:p:h") .. "/docs/build/index.html & sleep 5",
                available = exists("docs", "build", "index.html"),
            },
            {
                name = "Open Documentation Server",
                cmd = "browser http://localhost:8000 & sleep 5",
                available = has_docs,
            },
            {
                name = "Run Documentation Tests",
                task_name = project .. " Doc Test",
                cmd = "~/.config/nvim/filetype/julia/docTest",
                tags = { TAG.TEST },
                available = has_docs,
            },
            {
                name = "Update Documentation Tests Output",
                task_name = project .. " Doc Test Update",
                cmd = "~/.config/nvim/filetype/julia/docTestUpdate",
                available = has_docs,
            },
            {
                name = "Format " .. project,
                task_name = project .. " Formatting",
                cmd = julia_command
                    .. [[ -e 'using JuliaFormatter, ]]
                    .. project
                    .. [[; format(]]
                    .. project
                    .. [[, format_markdown=true, verbose=true)']],
                available = is_project,
            },
            {
                name = "Test Package",
                task_name = project .. " Test Suite",
                cmd = julia_command .. "--project test/runtests.jl",
                tags = { TAG.TEST },
                available = has_test,
            },
            {
                name = "Test Coverage",
                task_name = project .. " Test Coverage",
                cmd = julia_command .. "--project --code-coverage=user test/runtests.jl",
                tags = { TAG.TEST },
                available = has_test,
            },
            {
                name = "Package Benchmarks",
                task_name = project .. " Bench Suite",
                cmd = julia_command .. [[-e 'using PkgBenchmark; benchmarkpkg("]] .. project .. [[")']],
                available = has_benchmark,
            },
            {
                name = "Retune Benchmarks",
                task_name = project .. " Retune Bench",
                cmd = julia_command .. [[-e 'using PkgBenchmark; benchmarkpkg("]] .. project .. [[, retune=true")']],
                available = has_benchmark,
            },
            {
                name = "Run Julia File (" .. vim.fn.expand("%:t:r") .. ")",
                task_name = "Running " .. vim.fn.expand("%:t:r"),
                cmd = julia_command .. vim.fn.expand("%:p"),
                available = is_file,
            },
            {
                name = "Run Julia File in Project (" .. vim.fn.expand("%:t:r") .. ")",
                task_name = "Running " .. vim.fn.expand("%:t:r"),
                cmd = julia_command .. "--project " .. vim.fn.expand("%:p"),
                available = is_file,
            },
            {
                name = "Run Julia File Interactivly (" .. vim.fn.expand("%:t:r") .. ")",
                task_name = "Running " .. vim.fn.expand("%:t:r") .. "Interactivly",
                cmd = julia_command .. "-i " .. vim.fn.expand("%:p"),
                available = is_file,
            },
            {
                name = "Profile Package Imports",
                task_name = project .. " Profile Imports",
                cmd = [[julia -e 'using InteractiveUtils; @time_imports using ]] .. project .. "'",
                available = is_project,
            },
            {
                name = "Profile File (" .. vim.fn.expand("%:t:r") .. ")",
                task_name = "Profiling " .. vim.fn.expand("%:t:r"),
                cmd = julia_command .. "-e ~/.config/nvim/filetype/julia/prof.jl " .. vim.fn.expand("%:p"),
                components = { "default", "unique", "user.load_prof" },
                available = is_file,
            },
            {
                name = "Run Build",
                task_name = project .. " Build",
                cmd = julia_command .. "--project -e 'using Pkg; Pkg.build(" .. project .. ")'",
                tags = { TAG.BUILD },
                available = has_build,
            },
            {
                name = "Precompile Package",
                task_name = project .. " Precompile",
                cmd = julia_command .. "--project -e 'using Pkg; Pkg.precompile()'",
                tags = { TAG.BUILD },
                available = is_project,
            },
            {
                name = "Package Compile",
                task_name = project .. " Compile",
                cmd = "julia --threads=auto --project ~/.config/nvim/filetype/julia/task_compileenv.jl " .. dir,
                tags = { TAG.BUILD },
                available = is_project,
            },
        }
        for _, entry in ipairs(commands) do
            local c = entry
            add({
                name = c.name,
                builder = function()
                    return {
                        name = c.task_name or c.name,
                        cmd = c.cmd,
                        components = c.components or { "default", "unique" },
                    }
                end,
                tags = c.tags,
            }, c.available)
        end

        -- Benchmark profiling entries found in the project (no neotest dependency).
        local profilable = is_project
                and vim.fn.systemlist(
                    [[rg --no-filename --no-heading --no-line-number -e ".*\[\"(.*?)\"\].*@benchmarkable(.*?)(setup\s*=\s*\((.*)\))?\$" -r "\$1║\$2║\$4" ]]
                        .. vim.fn.shellescape(dir)
                )
            or {}
        for _, line in ipairs(profilable) do
            local name, command, setup = line:match("(.+)║(.+)║(.*)")
            if name then
                add({
                    name = "Profile " .. name,
                    builder = function()
                        return {
                            name = name .. " profiling",
                            cmd = julia_command
                                .. "/home/viv/.config/nvim/filetype/julia/profBench.jl '"
                                .. dir
                                .. "' '"
                                .. command
                                .. "' '"
                                .. setup
                                .. "'",
                            components = { "default", "unique", "user.load_prof" },
                        }
                    end,
                }, true)
                add({
                    name = "Alloc Profile " .. name,
                    builder = function()
                        return {
                            name = name .. " profiling allocs",
                            cmd = julia_command
                                .. "/home/viv/.config/nvim/filetype/julia/profAllocBench.jl '"
                                .. dir
                                .. "' '"
                                .. command
                                .. "' '"
                                .. setup
                                .. "'",
                            components = { "default", "unique", "user.load_prof" },
                        }
                    end,
                }, true)
            end
        end

        add({
            name = "Benchmark against commit",
            builder = function()
                local function open_diff()
                    local action_state = require("telescope.actions.state")
                    local selected_entry = action_state.get_selected_entry()
                    local value = selected_entry["value"]
                    -- close Telescope window properly prior to switching windows
                    vim.api.nvim_win_close(0, true)
                    local task = require("overseer").new_task({
                        name = "Benchmark against " .. value,
                        cmd = [[julia -E 'using PkgBenchmark; res = judge("]]
                            .. project
                            .. '", "'
                            .. value
                            .. [[")
                                export_markdown("judgement.md", res)
                                ']],
                        components = { "default", "unique" },
                    })
                    task:start()
                end

                local function git_commits_against_head()
                    require("telescope.builtin").git_commits({
                        attach_mappings = function(_, map)
                            map("n", "<cr>", open_diff)
                            map("i", "<cr>", open_diff)
                            return true
                        end,
                    })
                end

                git_commits_against_head()

                return { cmd = "", name = "", components = { "user.dispose_now" } }
            end,
        }, has_benchmark)

        cb(ret)
    end,
}
