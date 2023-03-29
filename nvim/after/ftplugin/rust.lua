vim.bo.shiftwidth = 4
vim.bo.tabstop = 4
vim.bo.softtabstop = 2
vim.bo.textwidth = 0
vim.bo.expandtab = true
vim.bo.autoindent = true
vim.opt.relativenumber = true


local root_files = {
  "Cargo.toml",
  ".git",
}

local bin_name = "rust-analyzer"
local cmd = { '/Users/ecalabuig/.local/bin/' .. bin_name }

local root_dir = vim.fs.dirname(vim.fs.find(root_files, { upward = true })[1])

local start_rust_ls = function()
  vim.lsp.start({
    name = bin_name,
    cmd = cmd,
    root_dir = root_dir,
  })
end

start_rust_ls()
