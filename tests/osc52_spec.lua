local osc52 = require("cdprice.osc52")

describe("osc52 clipboard", function()
    local saved

    before_each(function()
        saved = { clipboard = vim.g.clipboard, tty = vim.env.SSH_TTY, conn = vim.env.SSH_CONNECTION }
        vim.g.clipboard = nil
        vim.env.SSH_TTY = nil
        vim.env.SSH_CONNECTION = nil
    end)

    after_each(function()
        vim.g.clipboard = saved.clipboard
        vim.env.SSH_TTY = saved.tty
        vim.env.SSH_CONNECTION = saved.conn
    end)

    it("is a no-op outside an ssh session", function()
        osc52.setup()
        assert.is_nil(vim.g.clipboard)
    end)

    it("sets the provider in an ssh session", function()
        vim.env.SSH_CONNECTION = "10.0.0.1 1 10.0.0.2 22"
        osc52.setup()
        assert.are.equal("osc52-ssh", vim.g.clipboard.name)
    end)

    it("leaves an existing provider alone", function()
        vim.env.SSH_TTY = "/dev/pts/0"
        vim.g.clipboard = { name = "other" }
        osc52.setup()
        assert.are.equal("other", vim.g.clipboard.name)
    end)

    it("copies with OSC 52 and pastes from the unnamed register", function()
        local p = osc52.provider()
        assert.are.equal("function", type(p.copy["+"]))
        assert.are.equal("function", type(p.copy["*"]))
        vim.fn.setreg("", "one\ntwo", "V")
        local lines, regtype = unpack(p.paste["+"]())
        assert.are.same({ "one", "two" }, lines)
        assert.are.equal("V", regtype)
    end)
end)
