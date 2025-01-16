vim.lsp.set_log_level(vim.lsp.log_levels["INFO"])

-- LSP settings.
--  This function gets run when an LSP connects to a particular buffer.
local on_attach = function(_, bufnr)
  -- Helper functions for creating keymaps more easily
  local map = function(mode, keys, func, desc)
    if desc then
      desc = 'LSP: ' .. desc
    end
    vim.keymap.set(mode, keys, func, { buffer = bufnr, desc = desc })
  end

  local nmap = function(keys, func, desc)
    map('n', keys, func, desc)
  end

  local imap = function(keys, func, desc)
    map('i', keys, func, desc)
  end

  nmap('<leader>lr', vim.lsp.buf.rename, '[R]e[n]ame')
  nmap('<leader>lca', vim.lsp.buf.code_action, '[C]ode [A]ction')
  vim.keymap.set('v', '<leader>lca', vim.lsp.buf.code_action, { buffer = bufnr, desc = '[Code] [A]ction range' })

  nmap('gd', vim.lsp.buf.definition, '[G]oto [D]efinition')
  -- nmap('<leader>fr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')
  nmap('gI', vim.lsp.buf.implementation, '[G]oto [I]mplementation')
  -- nmap('<leader>ds', require('telescope.builtin').lsp_document_symbols, '[D]ocument [S]ymbols')
  -- nmap('<leader>ws', require('telescope.builtin').lsp_dynamic_workspace_symbols, '[W]orkspace [S]ymbols')

  -- See `:help K` for why this keymap
  nmap('K', vim.lsp.buf.hover, 'Hover Documentation')
  imap('<C-k>', vim.lsp.buf.signature_help, 'Signature help')

  -- Lesser used LSP functionality
  nmap('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
  -- nmap('<leader>wa', vim.lsp.buf.add_workspace_folder, '[W]orkspace [A]dd Folder')
  -- nmap('<leader>wr', vim.lsp.buf.remove_workspace_folder, '[W]orkspace [R]emove Folder')
  -- nmap('<leader>wl', function()
  --   print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
  -- end, '[W]orkspace [L]ist Folders')

  -- A bit ugly that we depend on nvim-next here but oh well
  local next_integrations = require("nvim-next.integrations")
  local ndiag = next_integrations.diagnostic()
  vim.keymap.set("n", "[d",
    ndiag.goto_prev({ severity = { vim.diagnostic.severity.HINT, vim.diagnostic.severity.ERROR } }),
    { desc = "prev diagnostic" })
  vim.keymap.set("n", "[d",
    ndiag.goto_next({ severity = { vim.diagnostic.severity.HINT, vim.diagnostic.severity.ERROR } }),
    { desc = "next diagnostic" })
  vim.keymap.set("n", "[e", ndiag.goto_prev({ severity = vim.diagnostic.severity.ERROR }), { desc = "prev error" })
  vim.keymap.set("n", "]e", ndiag.goto_next({ severity = vim.diagnostic.severity.ERROR }), { desc = "next error" })

  -- Create a command `:Format` local to the LSP buffer
  vim.api.nvim_buf_create_user_command(bufnr, 'Format', function(_)
    vim.lsp.buf.format()
  end, { desc = 'Format current buffer with LSP' })
  vim.keymap.set("n", "<leader>=", "<cmd>Format<CR>")
end

local function lsp_handlers()
  local diagnostics = {
    Error = "",
    Hint = "",
    Information = "",
    Question = "",
    Warning = "",
  }
  local signs = {
    { name = "DiagnosticSignError", text = diagnostics.Error },
    { name = "DiagnosticSignWarn",  text = diagnostics.Warning },
    { name = "DiagnosticSignHint",  text = diagnostics.Hint },
    { name = "DiagnosticSignInfo",  text = diagnostics.Info },
  }
  for _, sign in ipairs(signs) do
    vim.fn.sign_define(sign.name, { texthl = sign.name, text = sign.text, numhl = sign.name })
  end

  -- LSP handlers configuration
  local config = {
    float = {
      focusable = true,
      style = "minimal",
      border = "rounded",
    },

    diagnostic = {
      signs = {
        active = signs,
      },
      underline = true,
      update_in_insert = false,
      severity_sort = true,
      float = {
        focusable = true,
        style = "minimal",
        border = "rounded",
        source = "always",
        header = "",
        prefix = "",
      },
    },
  }

  vim.diagnostic.config(config.diagnostic)
end

lsp_handlers()

local util = require('lspconfig/util')

local path = util.path

local function get_python_path(workspace)
  -- Use activated virtualenv.
  if vim.env.VIRTUAL_ENV then
    return path.join(vim.env.VIRTUAL_ENV, 'bin', 'python')
  end

  -- Find and use virtualenv in workspace directory.
  for _, pattern in ipairs({ '*', '.*' }) do
    local match = vim.fn.glob(path.join(workspace, pattern, 'pyvenv.cfg'))
    if match ~= '' then
      return path.join(path.dirname(match), 'bin', 'python')
    end
  end

  -- Fallback to system Python.
  -- return exepath('python3') or exepath('python') or 'python'
end

local root_files = {
  "pyproject.toml",
  ".venv",
  ".e",
  ".git",
}

local root_dir = vim.fs.dirname(vim.fs.find(root_files, { upward = true })[1])

local python_path = get_python_path(root_dir)

-- Enable the following language servers
--  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
--
--  Add any additional override configuration in the following tables. They will be passed to
--  the `settings` field of the server config. You must look up that documentation yourself.
local servers = {
  rust_analyzer = {},
  lua_ls = {
    Lua = {
      workspace = { checkThirdParty = false },
      telemetry = { enable = false },
    },
  },
  pylsp = {
    pylsp = {
      plugins = {
        jedi = {
          environment = python_path
        },
        pycodestyle = {
          enabled = false,
        },
        ruff = {
          enabled = true,
          -- enabled = false,
          formatEnabled = true,
          format = { "I" },
        },
        pylsp_mypy = {
          enabled = true,
          overrides = { "--python-executable", python_path, true },
          report_progress = true,
          live_mode = false,
          dmypy = false -- run mypy as daemon, which should be faster
        },
      }
    }
  },
}

-- Setup neovim lua configuration
require('neodev').setup()

-- nvim-cmp supports additional completion capabilities, so broadcast that to servers
local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities = require('cmp_nvim_lsp').default_capabilities(capabilities)

-- Ensure the servers above are installed
local mason_lspconfig = require('mason-lspconfig')

mason_lspconfig.setup {
  ensure_installed = vim.tbl_keys(servers),
}

mason_lspconfig.setup_handlers {
  function(server_name)
    require('lspconfig')[server_name].setup {
      capabilities = capabilities,
      on_attach = on_attach,
      settings = servers[server_name],
    }
  end,
}
