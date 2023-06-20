vim.bo.shiftwidth = 4
vim.bo.tabstop = 4
vim.bo.softtabstop = 2
vim.bo.textwidth = 0
vim.bo.expandtab = true
vim.bo.autoindent = true
vim.opt.relativenumber = true

local root_files = {
  "pyproject.toml",
  ".git",
}

-- local bin_name = "pylsp"
-- local cmd = { '/Users/ecalabuig/.pyenv/versions/pylsp/bin/' .. bin_name }
--
-- local root_dir = vim.fs.dirname(vim.fs.find(root_files, { upward = true })[1])
--
-- local start_python_ls = function()
--   vim.lsp.start({
--     name = "python-lsp-server",
--     cmd = cmd,
--     root_dir = root_dir,
--     -- workspace_folders = {
--     --   { uri = 'file://' .. root_dir, name = 'root_dir' },
--     --   { uri = 'file://' .. '/Users/ecalabuig/projects/test-python-lsp/.venv/bin/', name = 'venv' },
--     -- },
--     -- settings = {},
--   })
-- end
--
-- start_python_ls()

vim.keymap.set('n', '<leader>D', 'Oimport pdb; pdb.set_trace()  # fmt: skip<ESC>', {})
