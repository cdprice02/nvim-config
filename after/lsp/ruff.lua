-- Ruff's native language server: lint diagnostics and code actions. Hover
-- is switched off on attach (lua/cdprice/lazy/lsp.lua) so basedpyright's
-- wins. Editor settings override project files, so lineLength is withheld
-- where the project configures Ruff.
local ruff_config = require("cdprice.ruff_config")

---@type vim.lsp.Config
return {
    init_options = {
        settings = {
            lineLength = ruff_config.line_length,
        },
    },
    before_init = function(params, config)
        if config.root_dir and ruff_config.in_project(config.root_dir) then
            params.initializationOptions = { settings = vim.empty_dict() }
        end
    end,
}
