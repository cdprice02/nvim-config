-- A Nix-delivered config is read-only, lazy-lock.json included, while lazy.nvim
-- rewrites the lockfile after every install, update and restore.
describe("read-only config", function()
    it("restores plugins without writing next to the config", function()
        local root = assert(os.getenv("NVIM_CONFIG_ROOT"))
        local tmp = vim.fn.tempname()
        local config = tmp .. "/config/nvim"
        vim.fn.mkdir(config, "p")
        for _, entry in ipairs({ "init.lua", "lazy-lock.json", "lua", "after" }) do
            local out = vim.system({ "cp", "-R", root .. "/" .. entry, config }):wait()
            assert.are.equal(0, out.code, out.stderr)
        end
        local lockfile = config .. "/lazy-lock.json"
        assert(vim.uv.fs_chmod(lockfile, 292)) -- 0444
        local pins = vim.fn.readfile(lockfile)

        -- Twice: the second start finds the writable copy the first one made.
        for _ = 1, 2 do
            local result = vim.system({ vim.v.progpath, "--headless", "+Lazy! restore", "+qa!" }, {
                text = true,
                env = { XDG_CONFIG_HOME = tmp .. "/config", XDG_STATE_HOME = tmp .. "/state" },
            }):wait(110000)

            local output = result.stdout .. result.stderr
            assert.are.equal(0, result.code, output)
            assert.is_nil(output:find("Permission denied", 1, true), output)
        end
        assert.are.same(pins, vim.fn.readfile(lockfile))
    end)
end)
