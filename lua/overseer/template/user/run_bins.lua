local files = require("overseer.files")

return {
    generator = function(opts, cb)
        if not opts.dir then
            cb({})
            return
        end
        local priority = 200
        local scripts = vim.tbl_filter(function(filename)
            return filename:match("%.sh$")
        end, files.list_files(opts.dir))
        local ret = {}
        for _, entry in ipairs(scripts) do
            local filename = entry
            table.insert(ret, {
                name = filename,
                params = {
                    args = { optional = true, type = "list", delimiter = " " },
                },
                priority = priority,
                builder = function(params)
                    return {
                        cmd = { vim.fs.joinpath(opts.dir, filename) },
                        args = params.args,
                    }
                end,
            })
            priority = priority + 1
        end

        if files.exists(vim.fs.joinpath(opts.dir, "bin")) then
            local bins = vim.tbl_filter(function(filename)
                return vim.fn.executable(filename)
            end, files.list_files(vim.fs.joinpath(opts.dir, "bin")))
            for _, entry in ipairs(bins) do
                local filename = entry
                table.insert(ret, {
                    name = filename,
                    params = {
                        args = { optional = true, type = "list", delimiter = " " },
                    },
                    priority = priority,
                    builder = function(params)
                        return {
                            cmd = { vim.fs.joinpath(opts.dir, "bin", filename) },
                            args = params.args,
                        }
                    end,
                })
                priority = priority + 1
            end
        end

        cb(ret)
    end,
}
