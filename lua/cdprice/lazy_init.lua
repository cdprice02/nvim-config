-- Bootstrap lazy.nvim, then load every spec under lua/cdprice/lazy/.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    local out = vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "--branch=stable",
        "https://github.com/folke/lazy.nvim.git",
        lazypath,
    })
    if vim.v.shell_error ~= 0 then
        error("Failed to clone lazy.nvim:\n" .. out)
    end
end
vim.opt.rtp:prepend(lazypath)

-- lazy.nvim rewrites its lockfile after installs, updates and restores, and a
-- Nix-delivered config is read-only. Use a writable copy there, refreshed on
-- every start so the committed pins stay authoritative.
local lockfile = vim.fn.stdpath("config") .. "/lazy-lock.json"
if not vim.uv.fs_access(lockfile, "W") then
    local state = vim.fn.stdpath("state")
    local copy = state .. "/lazy-lock.json"
    vim.fn.mkdir(state, "p")
    -- The copy inherits the source's read-only mode, so it has to be made
    -- writable, both for lazy.nvim and for the next start's overwrite.
    assert(vim.uv.fs_copyfile(lockfile, copy))
    assert(vim.uv.fs_chmod(copy, 420)) -- 0644
    lockfile = copy
end

require("lazy").setup({
    spec = "cdprice.lazy",
    lockfile = lockfile,
    change_detection = { notify = false },
    -- Plugins are pinned by the committed lazy-lock.json; update deliberately
    -- with :Lazy update, then commit the lockfile.
    checker = { enabled = false },
})
