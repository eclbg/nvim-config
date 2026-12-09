return {
  {
    'nvim-telescope/telescope.nvim',
    tag = 'v0.2.1',
    dependencies = { 'nvim-lua/plenary.nvim', "BurntSushi/ripgrep" },
    config = function()
      local actions = require "telescope.actions"
      local action_state = require "telescope.actions.state"
      local exclusions = require "eclbg.telescope_exclusions"
      -- Reveal long paths without moving focus away from the search prompt.
      local function jump_results(command)
        return function(prompt_bufnr)
          local picker = action_state.get_current_picker(prompt_bufnr)
          vim.api.nvim_win_call(picker.results_win, function()
            vim.cmd("normal! " .. command)
          end)
        end
      end
      local results_start = jump_results("0zs") -- First character at the left edge.
      local results_end = jump_results("$ze") -- Last character at the right edge.
      require("telescope").setup({
        pickers = {
          find_files = {
            attach_mappings = function(prompt_bufnr, map)
              exclusions.attach(prompt_bufnr)
              local picker = action_state.get_current_picker(prompt_bufnr)
              local set_selection = picker.set_selection
              -- Telescope resets the results cursor to column zero on selection changes.
              -- Preserve horizontal scroll so neighboring filenames stay easy to compare.
              picker.set_selection = function(self, row)
                local leftcol = vim.api.nvim_win_call(self.results_win, function()
                  return vim.fn.winsaveview().leftcol
                end)
                set_selection(self, row)
                if leftcol > 0 then
                  vim.api.nvim_win_call(self.results_win, function()
                    local view = vim.fn.winsaveview()
                    -- Keep the cursor within the restored view so redraw does not reset it.
                    view.col = math.max(0, vim.fn.virtcol2col(self.results_win, view.lnum, leftcol + 1) - 1)
                    view.leftcol = leftcol
                    vim.fn.winrestview(view)
                  end)
                end
              end
              -- Arrow-free beginning/end shortcuts; Alt scrolling is used elsewhere.
              map({ "i", "n" }, "<C-a>", results_start)
              map({ "i", "n" }, "<C-e>", results_end)
              -- Switch the preview between file contents and its aerial outline.
              map({ "i", "n" }, "<C-o>", actions.cycle_previewers_next)
              return true
            end,
          },
          live_grep = {
            attach_mappings = exclusions.attach,
          },
          buffers = {
            mappings = {
              i = {
                ["<leader>q"] = actions.delete_buffer + actions.move_to_top,
              }
            }
          }
        },
        extensions = {
          aerial = {
            -- Display symbols as <root>.<parent>.<symbol>
            show_nesting = {
              ["_"] = false, -- This key will be the default
              python = true,
              json = true,   -- You can set the option for specific filetypes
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
    'ghostbuster91/nvim-next',
    config = function()
      local next_builtins = require('nvim-next.builtins')
      require("nvim-next").setup({
        default_mappings = {
          repeat_style = "directional",
        },
        items = {
          next_builtins.f,
          next_builtins.t
        }
      })
    end
  },
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local treesitter = require("nvim-treesitter")
      local install_languages = { "vim", "vimdoc", "lua", "python", "bash" }

      treesitter.setup({})

      local installed = treesitter.get_installed()
      local missing = {}
      for _, lang in ipairs(install_languages) do
        if not vim.tbl_contains(installed, lang) then
          table.insert(missing, lang)
        end
      end
      if #missing > 0 then
        treesitter.install(missing)
      end

      local group = vim.api.nvim_create_augroup("eclbg-treesitter", { clear = true })
      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        callback = function(args)
          if pcall(vim.treesitter.start, args.buf) then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
    },
    config = function()
      require("nvim-treesitter-textobjects").setup({
        select = {
          lookahead = true,
          selection_modes = {
            ["@parameter.outer"] = "v",
            ["@function.outer"] = "V",
            ["@class.outer"] = "V",
          },
        },
        move = {
          set_jumps = true,
        },
      })

      local select = require("nvim-treesitter-textobjects.select")
      local move = require("nvim-treesitter-textobjects.move")
      local swap = require("nvim-treesitter-textobjects.swap")

      vim.keymap.set({ "x", "o" }, "am", function()
        select.select_textobject("@function.outer", "textobjects")
      end)
      vim.keymap.set({ "x", "o" }, "im", function()
        select.select_textobject("@function.inner", "textobjects")
      end)
      vim.keymap.set({ "x", "o" }, "ac", function()
        select.select_textobject("@class.outer", "textobjects")
      end)
      vim.keymap.set({ "x", "o" }, "ic", function()
        select.select_textobject("@class.inner", "textobjects")
      end)
      vim.keymap.set({ "x", "o" }, "as", function()
        select.select_textobject("@local.scope", "locals")
      end)

      vim.keymap.set({ "n", "x", "o" }, "]m", function()
        move.goto_next_start("@function.outer", "textobjects")
      end)
      vim.keymap.set({ "n", "x", "o" }, "]]", function()
        move.goto_next_start("@class.outer", "textobjects")
      end)
      vim.keymap.set({ "n", "x", "o" }, "]M", function()
        move.goto_next_end("@function.outer", "textobjects")
      end)
      vim.keymap.set({ "n", "x", "o" }, "][", function()
        move.goto_next_end("@class.outer", "textobjects")
      end)
      vim.keymap.set({ "n", "x", "o" }, "[m", function()
        move.goto_previous_start("@function.outer", "textobjects")
      end)
      vim.keymap.set({ "n", "x", "o" }, "[[", function()
        move.goto_previous_start("@class.outer", "textobjects")
      end)
      vim.keymap.set({ "n", "x", "o" }, "[M", function()
        move.goto_previous_end("@function.outer", "textobjects")
      end)
      vim.keymap.set({ "n", "x", "o" }, "[]", function()
        move.goto_previous_end("@class.outer", "textobjects")
      end)

      vim.keymap.set("n", "<leader>s", function()
        swap.swap_next("@parameter.inner", "textobjects")
      end)
      vim.keymap.set("n", "<leader>S", function()
        swap.swap_previous("@parameter.inner", "textobjects")
      end)
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-context",
    config = function()
      require("treesitter-context").setup({
        max_lines = 5,
        multiline_threshold = 1,
        trim_scope = 'inner',
        multiwindow = true,
        zindex = 41,
      })
    end
  },
  "norcalli/nvim-colorizer.lua",
  "tpope/vim-fugitive",
  {
    -- Treesitter syntax highlighting in fugitive diffs. Lazy-loads itself, so don't lazy-load it here.
    "barrettruth/diffs.nvim",
    lazy = false,
    init = function()
      vim.g.diffs = {
        view = { prefix = false }, -- hide +/- and rely on line backgrounds
        integrations = { fugitive = true },
      }
    end,
  },
  {
    "tpope/vim-rhubarb",
    dependencies = {
      "tpope/vim-fugitive"
    }
  },
  {
    "shumphrey/fugitive-gitlab.vim",
    dependencies = {
      "tpope/vim-fugitive"
    }
  },
  { -- LSP Configuration & Plugins
    'neovim/nvim-lspconfig',
    dependencies = {
      -- Mason and mason-lspconfig used to be here
      { 'williamboman/mason.nvim', config = true },
      { 'williamboman/mason-lspconfig.nvim' },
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
        options = { theme = "onelight" },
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
      { "L3MON4D3/LuaSnip" },
      { "saadparwaiz1/cmp_luasnip" },
      { "windwp/nvim-autopairs" },
    },
    config = function()
      -- TODO: call cmp config
      require("eclbg.nvim-cmp")
    end
  },
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = true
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
      local mux = 'auto'
      -- Prefer the inner multiplexer when tmux is running inside Rex.
      if vim.env.REX_BLOCK and not (vim.env.TMUX and vim.env.TMUX_PANE) then
        local directions = { h = 'left', j = 'down', k = 'up', l = 'right', p = 'prev' }
        mux = {
          navigate = function(_, direction)
            local output = vim.fn.system({
              'rex', '--autostart=false', '--timeout=1s',
              'focus', directions[direction],
            })
            if vim.v.shell_error ~= 0 then
              vim.notify('Navigator: Rex focus failed: ' .. output, vim.log.levels.WARN)
            end
          end,
        }
      end
      require("Navigator").setup({ mux = mux })
      vim.keymap.set({ 'v', 'n', 't' }, '<C-h>', '<CMD>NavigatorLeft<CR>')
      vim.keymap.set({ 'v', 'n', 't' }, '<C-l>', '<CMD>NavigatorRight<CR>')
      vim.keymap.set({ 'v', 'n', 't' }, '<C-k>', '<CMD>NavigatorUp<CR>')
      vim.keymap.set({ 'v', 'n', 't' }, '<C-j>', '<CMD>NavigatorDown<CR>')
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
  { "stevearc/dressing.nvim" },
  { "sindrets/diffview.nvim" },
  -- {
  --   "harrisoncramer/gitlab.nvim",
  --   dependencies = {
  --     "MunifTanjim/nui.nvim",
  --     "nvim-lua/plenary.nvim",
  --     "sindrets/diffview.nvim",
  --     "stevearc/dressing.nvim",     -- Recommended but not required. Better UI for pickers.
  --     "nvim-tree/nvim-web-devicons" -- Recommended but not required. Icons in discussion tree.
  --   },
  --   enabled = true,
  --   build = function() require("gitlab.server").build(true) end, -- Builds the Go binary
  --   config = function()
  --     local gitlab = require("gitlab")
  --     gitlab.setup()
  --     vim.keymap.set("n", "<leader>glb", gitlab.choose_merge_request, { desc = "[GitLab] choose_merge_request" })
  --     vim.keymap.set("n", "<leader>glb", gitlab.choose_merge_request, { desc = "[GitLab] choose_merge_request" })
  --     vim.keymap.set("n", "<leader>glr", gitlab.review, { desc = "[GitLab] review" })
  --     vim.keymap.set("n", "<leader>gls", gitlab.summary, { desc = "[GitLab] summary" })
  --     vim.keymap.set("n", "<leader>glA", gitlab.approve, { desc = "[GitLab] approve" })
  --     vim.keymap.set("n", "<leader>glR", gitlab.revoke, { desc = "[GitLab] revoke" })
  --     vim.keymap.set("n", "<leader>glc", gitlab.create_comment, { desc = "[GitLab] create_comment" })
  --     vim.keymap.set("v", "<leader>glc", gitlab.create_multiline_comment, { desc = "[GitLab] create_multiline_comment" })
  --     vim.keymap.set("v", "<leader>glC", gitlab.create_comment_suggestion, { desc = "[GitLab] create_comment_suggestion" })
  --     vim.keymap.set("n", "<leader>glO", gitlab.create_mr, { desc = "[GitLab] create_mr" })
  --     vim.keymap.set("n", "<leader>glm", gitlab.move_to_discussion_tree_from_diagnostic,
  --       { desc = "[GitLab] move_to_discussion_tree_from_diagnostic" })
  --     vim.keymap.set("n", "<leader>gln", gitlab.create_note, { desc = "[GitLab] create_note" })
  --     vim.keymap.set("n", "<leader>gld", gitlab.toggle_discussions, { desc = "[GitLab] toggle_discussions" })
  --     vim.keymap.set("n", "<leader>glaa", gitlab.add_assignee, { desc = "[GitLab] add_assignee" })
  --     vim.keymap.set("n", "<leader>glad", gitlab.delete_assignee, { desc = "[GitLab] delete_assignee" })
  --     vim.keymap.set("n", "<leader>glla", gitlab.add_label, { desc = "[GitLab] add_label" })
  --     vim.keymap.set("n", "<leader>glld", gitlab.delete_label, { desc = "[GitLab] delete_label" })
  --     vim.keymap.set("n", "<leader>glra", gitlab.add_reviewer, { desc = "[GitLab] add_reviewer" })
  --     vim.keymap.set("n", "<leader>glrd", gitlab.delete_reviewer, { desc = "[GitLab] delete_reviewer" })
  --     vim.keymap.set("n", "<leader>glp", gitlab.pipeline, { desc = "[GitLab] pipeline" })
  --     vim.keymap.set("n", "<leader>glo", gitlab.open_in_browser, { desc = "[GitLab] open_in_browser" })
  --     vim.keymap.set("n", "<leader>glM", gitlab.merge, { desc = "[GitLab] merge" })
  --     vim.keymap.set("n", "<leader>glu", gitlab.copy_mr_url, { desc = "[GitLab] copy_mr_url" })
  --     vim.keymap.set("n", "<leader>glP", gitlab.publish_all_drafts, { desc = "[GitLab] publish_all_drafts" })
  --     vim.keymap.set("n", "<leader>glD", gitlab.toggle_draft_mode, { desc = "[GitLab] toggle_draft_mode" })
  --   end,
  -- },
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
        attach_mode = "window",
        treesitter = {
          update_delay = 300,
        },
        disable_max_lines = 0,
        disable_max_size = 0,
        keymaps = {
          ["<C-j>"] = false,
          ["<C-k>"] = false,
        },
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
  },
  {
    'kevinhwang91/nvim-bqf',
    config = function()
      require('bqf').setup({
        func_map = {
          prevfile = '',
          nextfile = ''
        }
      })
    end
  },
  {
    {
      'junegunn/fzf',
      config = function()
        -- Only needed when the plugin is added for the first time
        -- vim.fn['fzf#install']()
      end
    }
  },
  {
    {
      'nvim-tree/nvim-tree.lua',
      version = "*",
      dependencies = {
        "nvim-tree/nvim-web-devicons",
      },
      config = function()
        require("nvim-tree").setup({
          hijack_netrw = false,
          sort = {
            sorter = "case_sensitive",
          },
          view = {
            width = 30,
            relativenumber = true
          },
          renderer = {
            group_empty = true,
          },
          filters = {
            dotfiles = true,
          },
        })
      end
    }
  },
  {
    'MeanderingProgrammer/render-markdown.nvim',
    dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-mini/mini.nvim' },            -- if you use the mini.nvim suite
    -- dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-mini/mini.icons' },        -- if you use standalone mini plugins
    -- dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' }, -- if you prefer nvim-web-devicons
    ---@module 'render-markdown'
    ---@type render.md.UserConfig
    opts = {},
    config = function()
      require('render-markdown').setup(
        {
          enabled=false,
          heading = {
            sign = false,
            width = 'block',
            icons = {'# ', '## ', '### ', '#### ', '##### ', '###### '},
            position = 'inline'
          }
        }
      )
    end
  }
}
