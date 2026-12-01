-- Clipboard provider for SSH sessions, a no-op everywhere else.
--
-- Nvim detects OSC 52 support by asking the terminal, and a multiplexer in
-- between can swallow that query, leaving no clipboard at all over ssh. So
-- declare the provider instead: copy goes out as OSC 52 (tmux forwards it
-- with set-clipboard on).
--
-- Paste can't ask the terminal back: most terminals refuse clipboard reads,
-- and a pending query hangs the paste. It reads the unnamed register, so "+p
-- inserts the last yank; the terminal's own paste handles outside text.
local M = {}

local function paste()
    return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
end

--- The vim.g.clipboard table used in an SSH session.
function M.provider()
    local osc52 = require("vim.ui.clipboard.osc52")
    return {
        name = "osc52-ssh",
        copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
        paste = { ["+"] = paste, ["*"] = paste },
    }
end

--- Leaves an existing provider alone (WSL sets its own first).
function M.setup()
    local over_ssh = (vim.env.SSH_TTY or vim.env.SSH_CONNECTION) ~= nil
    if over_ssh and vim.g.clipboard == nil then
        vim.g.clipboard = M.provider()
    end
end

return M
