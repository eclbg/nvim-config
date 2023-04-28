return {
  {
    'nvim-telescope/telescope.nvim', tag = '0.1.1',
    dependencies = { 'nvim-lua/plenary.nvim', "BurntSushi/ripgrep" },
  },
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup {
        ensure_installed = { "vim", "help", "lua", "python", "bash" },
        highlight = {
          enable = true,
          additional_vim_regex_highlighting = false,
        },
        auto_install = true
      }
    end
  },
  "tpope/vim-fugitive",
  {
    "shortcuts/no-neck-pain.nvim",
    config = function()
    end
  },
  {
    'akinsho/bufferline.nvim',
    version = "3.x",
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = function()
      require("bufferline").setup({
        options = {
          numbers = "ordinal",
          indicator = {
            style = "icon"
          },
          show_buffer_close_icons = false,
          diagnostics = 'nvim_lsp',
          hover = {
            enabled = false
          }
        }
      })
    end
  },
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = function()
      require("lualine").setup({
        options = { theme = "OceanicNext" }
      })
    end
  },
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      { "hrsh7th/cmp-nvim-lsp" },
      { "hrsh7th/cmp-nvim-lua" },
      { "hrsh7th/cmp-buffer" },
      { "hrsh7th/cmp-path" },
      { "hrsh7th/cmp-cmdline" },
      { "onsails/lspkind.nvim" }
    },
    config = function()
      require("config.nvim-cmp")
    end
  },
  {
    "echasnovski/mini.nvim",
    config = function()
      require("config.mini")
    end
  },
  {
    'tpope/vim-obsession',
  },
  {
    'tpope/vim-sleuth'
  },
  {
    "numToStr/Navigator.nvim",
    config = function()
      require("Navigator").setup()
      vim.keymap.set({ 'n', 't' }, '<C-h>', '<CMD>NavigatorLeft<CR>')
      vim.keymap.set({ 'n', 't' }, '<C-l>', '<CMD>NavigatorRight<CR>')
      vim.keymap.set({ 'n', 't' }, '<C-k>', '<CMD>NavigatorUp<CR>')
      vim.keymap.set({ 'n', 't' }, '<C-j>', '<CMD>NavigatorDown<CR>')
    end
  },
  { 'mbbill/undotree'}
}
