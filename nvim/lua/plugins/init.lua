return {
  {
    'nvim-telescope/telescope.nvim',
    tag = '0.1.8',
    dependencies = { 'nvim-lua/plenary.nvim', "BurntSushi/ripgrep" },
    config = function ()
      require("telescope").setup({
        extensions = {
          aerial = {
            -- Display symbols as <root>.<parent>.<symbol>
            show_nesting = {
              ["_"] = false, -- This key will be the default
              python = true,
              json = true, -- You can set the option for specific filetypes
              yaml = true,
            },
            -- Available modes: symbols, lines, both
            show_columns = "lines",
          },
        },
      })
    end
  },
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      local configs = require("nvim-treesitter.configs")

      configs.setup {
        ensure_installed = { "vim", "vimdoc", "lua", "python", "bash" },
        highlight = {
          enable = true,
          additional_vim_regex_highlighting = { "python" },
        },
      }
    end
  },
  "norcalli/nvim-colorizer.lua",
  "tpope/vim-fugitive",
  { -- LSP Configuration & Plugins
    'neovim/nvim-lspconfig',
    dependencies = {
      -- Mason and mason-lspconfig used to be here
      { 'williamboman/mason.nvim', config = true },
      'williamboman/mason-lspconfig.nvim',
      -- Useful status updates for LSP
      -- NOTE: `opts = {}` is the same as calling `require('fidget').setup({})`
      { 'j-hui/fidget.nvim',       opts = {} },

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
      window = {
        width = 140
      },
      plugins = {
        gitsigns = { enabled = true },
        --     tmux = { enabled = true }
      }
    }
  },
  {
    "ruifm/gitlinker.nvim",
    config = function()
      require("gitlinker").setup({
        mappings = "<leader>ly"
      })
    end
  },
  {
    'akinsho/bufferline.nvim',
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
        options = { theme = "OceanicNext" },
        sections = {
          lualine_a = { 'mode' },
          lualine_b = { { 'branch', fmt = function(str) return str:sub(1, 20) end }, 'diff', 'diagnostics' },
          lualine_c = { 'filename' },
          lualine_x = { 'encoding', 'fileformat', 'filetype' },
          lualine_y = { 'filesize' },
          lualine_z = { 'location' },
        }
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
  { "ellisonleao/glow.nvim", config = true, cmd = "Glow" },
  {
    "nvim-treesitter/nvim-treesitter-context",
    config = function()
      require("treesitter-context").setup({
        max_lines = 5,
        multiline_threshold = 1,
        trim_scope = 'inner'
      })
    end
  },
  {
  {
    'stevearc/aerial.nvim',
    opts = {},
    -- Optional dependencies
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons"
    },
    config = function()
      require("aerial").setup({
        layout = {
          default_direction = "prefer_left",
          placement = "window",
          width = 30,
          preserve_equality = true,
        },
        manage_folds = true,
        attach_mode = "global",
        -- optionally use on_attach to set keymaps when aerial has attached to a buffer
        on_attach = function(bufnr)
          -- Jump forwards/backwards with '{' and '}'
          vim.keymap.set("n", "{", "<cmd>AerialPrev<CR>", { buffer = bufnr })
          vim.keymap.set("n", "}", "<cmd>AerialNext<CR>", { buffer = bufnr })
        end,
      })
      -- You probably also want to set a keymap to toggle aerial
      vim.keymap.set("n", "<leader>a", "<cmd>AerialToggle!<CR>")
    end
  },
  {
    'stevearc/stickybuf.nvim',
    opts = {},
    config = function()
      require("stickybuf").setup()
    end
  }
}
