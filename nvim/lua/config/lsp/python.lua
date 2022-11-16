local root_files = {
  "pyproject.toml",
  ".git",
}

local bin_name = "pylsp"
local cmd = { bin_name }

vim.api.nvim_create_autocmd("FileType", {
  pattern = "*.py",
  callback = function()
    vim.lsp.start({
      name = "python-lsp-server",
      cmd = cmd,
      root_dir = vim.fs.dirname(vim.fs.find(root_files, { upward = true })[1]),
      settings = {
        -- Lua = {
        --   runtime = {
        --     version = "LuaJIT",
        --   },
        --   diagnostics = {
        --     globals = { "vim" },
        --   },
        --   workspace = {
        --     library = vim.api.nvim_get_runtime_file("", true),
        --   },
        --   telemetry = {
        --     enable = false,
        --   },
        -- },
      },
    })
  end,
})

