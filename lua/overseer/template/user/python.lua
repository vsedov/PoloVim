local files = require("overseer.files")

local function in_project(dir)
    return files.exists(vim.fs.joinpath(dir, "requirements.txt"))
        or files.exists(vim.fs.joinpath(dir, "pyproject.toml"))
        or files.exists(vim.fs.joinpath(dir, "poetry.toml"))
end

return {
    generator = function(opts, cb)
        local dir = opts.dir or vim.fn.getcwd()
        -- v2 has no `condition.callback`, so unavailable projects simply produce no templates.
        if not in_project(dir) and opts.filetype ~= "python" then
            cb({})
            return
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
        local has_main = files.exists(vim.fs.joinpath(dir, "main.py"))
        local has_docs = files.exists(vim.fs.joinpath(dir, "docs"))

        add({
            name = "Run main.py",
            builder = function()
                return {
                    name = "Running main.py",
                    cmd = "python main.py",
                    components = { "default", "unique" },
                }
            end,
            priority = 1,
        }, has_main)

        add({
            name = "Run main.pyw",
            builder = function()
                return {
                    name = "Running main.pyw",
                    cmd = "python main.pyw",
                    components = { "default", "unique" },
                }
            end,
            priority = 1,
        }, files.exists(vim.fs.joinpath(dir, "main.pyw")))

        add({
            name = "Profile main.py",
            builder = function()
                return {
                    name = "Profile main.py",
                    cmd = "py-spy record -o profile.svg -- python main.py",
                    components = { "default", "unique" },
                }
            end,
            priority = 1,
        }, has_main)

        add({
            name = "Live profile main.py",
            builder = function()
                return {
                    name = "Live profile main.py",
                    cmd = "py-spy top -- python main.py",
                    components = { "default", "unique" },
                }
            end,
            priority = 1,
        }, has_main)

        add({
            name = "Open profile data",
            builder = function()
                return {
                    name = "Open profile data",
                    cmd = "browser profile.svg",
                    components = { "default", "unique" },
                }
            end,
            priority = 1,
        }, has_main)

        add({
            name = "Build Documentation (html)",
            builder = function()
                return {
                    name = "Building HTML Docs",
                    cmd = "sphinx-build -b html docs/source docs/build/html",
                    components = { "default", "unique" },
                }
            end,
        }, has_docs)

        add({
            name = "Build Documentation (pdf)",
            builder = function()
                return {
                    name = "Building PDF Docs",
                    cmd = "make latexpdf",
                    cwd = "docs",
                    components = { "default", "unique" },
                }
            end,
        }, has_docs)

        add({
            name = "Format all",
            builder = function()
                return {
                    name = "Format all files",
                    cmd = "ruff format .",
                    components = { "default", "unique" },
                }
            end,
        }, true)

        add({
            name = "Lint all",
            builder = function()
                return {
                    name = "Lint all files",
                    cmd = "ruff check --watch .",
                    components = { "default", "unique" },
                }
            end,
        }, true)

        add({
            name = "Type check all",
            builder = function()
                return {
                    name = "Type check all files",
                    cmd = "basedpyright --watch .",
                    components = { "default", "unique" },
                }
            end,
        }, true)

        cb(ret)
    end,
}
