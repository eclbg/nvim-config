return {
  { 'eclbg/oceanic-next',        priority = 1000,    branch = "eclbg" },
  { 
    'catppuccin/nvim',
    priority = 1000,
    config = function()
      vim.cmd("colorscheme catppuccin-latte")
    end
  },
  { "sainnhe/everforest" },
  { "bluz71/vim-nightfly-colors" },
  { "rebelot/kanagawa.nvim" },
  {
    "olimorris/onedarkpro.nvim",
    priority = 1000, -- Ensure it loads first
    config = function()
      require('onedarkpro').setup({
        colors = {
          red = "#DDDDDD"
        }
      })
    end
  },
  {
    'projekt0n/github-nvim-theme',
    priority = 1000,
  }
}
