-- The line length Ruff gets where a project says nothing about Ruff itself.

local M = {}

M.line_length = 240

local function configures_ruff(name, dir)
    if name == "ruff.toml" or name == ".ruff.toml" then
        return true
    end
    if name ~= "pyproject.toml" then
        return false
    end
    -- Ruff ignores a pyproject.toml without a [tool.ruff] table.
    for line in io.lines(vim.fs.joinpath(dir, name)) do
        if line:match("^%s*%[tool%.ruff[%].]") then
            return true
        end
    end
    return false
end

--- Whether {dir} or a directory above it configures Ruff.
function M.in_project(dir)
    return #vim.fs.find(configures_ruff, { upward = true, path = dir }) > 0
end

return M
