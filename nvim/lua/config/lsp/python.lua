local root_files = {
  "pyproject.toml",
  ".git",
}

local bin_name = "pylsp"
local cmd = { '/Users/ecalabuig/.pyenv/versions/neovim_3.11/bin/pylsp' }

local start_python_ls = function()
  print("Starting python LSP")
  vim.lsp.start({
    name = "python-lsp-server",
    cmd = { '/Users/ecalabuig/.pyenv/versions/neovim_3.11/bin/pylsp' }, -- cmd,
    root_dir = '/Users/ecalabuig/projects/test-python-lsp/', -- vim.fs.dirname(vim.fs.find(root_files, { upward = true })[1]),
    settings = {},
  })
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "py",
  callback = start_python_ls,
})

local M = {}
M.start = start_python_ls
return M
