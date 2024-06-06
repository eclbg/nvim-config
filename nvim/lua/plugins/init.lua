return {
  {
    'nvim-telescope/telescope.nvim', tag = '0.1.5',
    dependencies = { 'nvim-lua/plenary.nvim', "BurntSushi/ripgrep" },
  },
  {
    "nvim-treesitter/nvim-treesitter",
    commit = '1938583',
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup {
        ensure_installed = { "vim", "vimdoc", "lua", "python", "bash" },
        highlight = {
          enable = true,
          additional_vim_regex_highlighting = {"python"},
        },
        auto_install = true
      }
    end
  },
  "nvim-treesitter/playground",
  "norcalli/nvim-colorizer.lua",
  "tpope/vim-fugitive",
  -- Automatically install LSPs to stdpath for neovim
  -- { 
  --   'williamboman/mason.nvim',
  --   config = function()
  --     require("mason").setup()
  --   end
  -- },
  -- 'williamboman/mason-lspconfig.nvim',
  { -- LSP Configuration & Plugins
    'neovim/nvim-lspconfig',
    dependencies = {
      -- Mason and mason-lspconfig used to be here
      { 'williamboman/mason.nvim', config = true},
      'williamboman/mason-lspconfig.nvim',
      -- Useful status updates for LSP
      -- NOTE: `opts = {}` is the same as calling `require('fidget').setup({})`
      { 'j-hui/fidget.nvim', opts = {} },

      -- Additional lua configuration, makes nvim stuff amazing!
      'folke/neodev.nvim',
    },
    config = function()
      require("eclbg.lsp")
    end
  },
  {
    "shortcuts/no-neck-pain.nvim",
    config = function()
    end
  },
  {
    "folke/zen-mode.nvim",
    opts = {
      -- your configuration comes here
      -- or leave it empty to use the default settings
      -- refer to the configuration section below
      plugins = {
        gitsigns = { enabled = true },
    --     tmux = { enabled = true }
      }
    }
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
      { "onsails/lspkind.nvim" },
      { "L3MON4D3/LuaSnip" }
    },
    config = function()
      -- TODO: call cmp config
      require("eclbg.nvim-cmp")
    end
  },
  {
    "echasnovski/mini.nvim",
    config = function()
      require("eclbg.mini")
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
  { 'mbbill/undotree' },
  { -- Add indentation guides even on blank lines
    'lukas-reineke/indent-blankline.nvim',
    -- Enable `lukas-reineke/indent-blankline.nvim`
    -- See `:help indent_blankline.txt`
    main = "ibl",
    config = function()
      require("ibl").setup({
        indent = {
          char = '┊',
        --   show_trailing_blankline_indent = false,
        },
        scope = { enabled = false },
      })
    end,
  },
  {"ellisonleao/glow.nvim", config = true, cmd = "Glow"}
}
