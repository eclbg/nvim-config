vim.bo.shiftwidth = 2
vim.bo.tabstop = 2
vim.bo.softtabstop = 2
vim.bo.textwidth = 120
vim.bo.expandtab = true
vim.bo.autoindent = true

local root_files = {
  ".luarc.json",
  ".luacheckrc",
  ".stylua.toml",
  "stylua.toml",
  "selene.toml",
  ".git",
}

local bin_name = "lua-language-server"
local cmd = { bin_name }

local start_lua_ls = function()
  vim.lsp.start({
    name = "sumneko",
    cmd = cmd,
    root_dir = vim.fs.dirname(vim.fs.find(root_files, { upward = true, stop = "/Users/ecalabuig/projects/" })[1]),
    settings = {
      Lua = {
        runtime = {
          version = "LuaJIT",
        },
        diagnostics = {
          globals = { "vim" },
        },
        workspace = {
          library = vim.api.nvim_get_runtime_file("", true),
          checkThirdParty = false,
        },
        telemetry = {
          enable = false,
        },
      },
    },
  })
end

start_lua_ls()
