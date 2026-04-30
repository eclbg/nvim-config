-- vim.g.python3_host_prog = "/Users/ecalabuig/.pyenv/versions/neovim_3.11/bin/python"
vim.opt.termguicolors = true

-- This is here for the nvim-tree plugin, which requires disabling netrw.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Example using a list of specs with the default options
vim.keymap.set("", "<Space>", "<Nop>", { noremap = true, silent = true })
vim.g.mapleader = " " -- Make sure to set `mapleader` before lazy so your mappings are correct

require("lazy").setup("plugins", {
  performance = {
    rtp = {
      reset = false,
    },
  },
})

-- LSP Config
-- require("eclbg.lsp")
-- vim.cmd [[command! StartPythonLS lua require('config.lsp.python').start()]]

require("eclbg.agents")
require("eclbg.utils")
