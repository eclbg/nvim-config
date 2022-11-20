local root_files = {
  "pyproject.toml",
  ".git",
}

local bin_name = "pylsp"
local cmd = { bin_name }

local start_python_ls = function()
  print("Starting python LSP")
  vim.lsp.start({
    name = "python-lsp-server",
    cmd = cmd,
    root_dir = vim.fs.dirname(vim.fs.find(root_files, { upward = true })[1]),
    settings = {
      -- pylsp = {
      --   plugins = {
      --     jedi = {
      --       env_vars = {
      --       }
      --     }
      --   }
      -- }
    },
  })
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "py",
  callback = start_python_ls,
})
