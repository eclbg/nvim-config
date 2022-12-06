local cmd = vim.cmd
local fn = vim.fn
local api = vim.api

-- Global object
_G.NVMM = {}

local packer_bootstrap = false -- Indicate first time installation

vim.g.python3_host_prog = "/Users/ecalabuig/.pyenv/versions/neovim_3.11/bin/python"

-- packer.nvim configuration
local conf = {
  profile = {
    enable = true,
    threshold = 0, -- the amount in ms that a plugins load time must be over for it to be included in the profile
  },

  display = {
    open_fn = function()
      return require("packer.util").float({ border = "rounded" })
    end,
  },
}

local function packer_init()
  -- Check if packer.nvim is installed
  local install_path = fn.stdpath("data") .. "/site/pack/packer/start/packer.nvim"
  if fn.empty(fn.glob(install_path)) > 0 then
    packer_bootstrap = fn.system({
      "git",
      "clone",
      "--depth",
      "1",
      "https://github.com/wbthomason/packer.nvim",
      install_path,
    })
    cmd([[packadd packer.nvim]])
  end

  -- Run PackerCompile if there are changes in this file
  local packerGrp = api.nvim_create_augroup("packer_user_config", { clear = true })
  api.nvim_create_autocmd(
    { "BufWritePost" },
    { pattern = "init.lua", command = "source <afile> | PackerCompile", group = packerGrp }
  )
end

local function plugins(use)
  use({ "wbthomason/packer.nvim" })
  use({ "kyazdani42/nvim-web-devicons" })
  use({
    "echasnovski/mini.nvim",
    config = function()
      require("config.mini")
    end
  })
  use({
    "nvim-telescope/telescope.nvim",
    tag = '0.1.0',
    requires = { { "nvim-lua/plenary.nvim" }, { "BurntSushi/ripgrep", opt = true } },
    config = function()
      require("telescope").setup()
    end
  })
  use({
    "nvim-treesitter/nvim-treesitter",
    requires = { { "nvim-treesitter/playground" } }
  })
  use({
    "nvim-lualine/lualine.nvim",
    requires = { 'kyazdani42/nvim-web-devicons', opt = true },
    config = function()
      require("lualine").setup({
        -- options = { theme = "nightfly" }
      })
    end
  })
  use({
    "folke/zen-mode.nvim",
    config = function()
      require("zen-mode").setup()
    end
  })
  use({
    "hrsh7th/nvim-cmp",
    requires = {
      { "hrsh7th/cmp-nvim-lsp" },
      { "hrsh7th/cmp-buffer" }
    },
    config = function()
      require("config.nvim-cmp")
    end
  })
  use({
    "akinsho/toggleterm.nvim",
    tag = '2.2.1',
    config = function()
      require("toggleterm").setup({
        open_mapping = [[<C-\>]],
        direction = "float",
        close_on_exit = true
      })
    end
  })

  -- Colorschemes
  use({ "bluz71/vim-nightfly-colors" })
  use({ "mhartington/oceanic-next" })
  use({ "sainnhe/everforest" })

  -- Bootstrap Neovim
  if packer_bootstrap then
    print("Neovim restart is required after installation!")
    require("packer").sync()
  end
end

-- LSP Config
require("config.lsp")

vim.cmd [[command! StartPythonLS lua require('config.lsp.python').start()]]

-- packer.nvim
packer_init()
local packer = require("packer")
packer.init(conf)
packer.startup(plugins)
