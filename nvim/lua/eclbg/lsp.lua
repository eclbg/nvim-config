vim.lsp.log.set_level(vim.log.levels.INFO)

local function apply_ruff_source_actions(bufnr)
  local ruff_client = vim.lsp.get_clients({ bufnr = bufnr, name = 'ruff' })[1]
  if not ruff_client then
    return
  end

  local args = {
    uri = vim.uri_from_bufnr(bufnr),
    version = vim.api.nvim_buf_get_changedtick(bufnr),
  }

  for _, command in ipairs({ 'ruff.applyOrganizeImports', 'ruff.applyAutofix' }) do
    ruff_client:request_sync('workspace/executeCommand', {
      command = command,
      arguments = { args },
    }, 1500, bufnr)
  end
end

-- LSP settings.
--  This function gets run when an LSP connects to a particular buffer.
local on_attach = function(client, bufnr)
  if client.name == "pylsp" then
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false
  end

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
  nmap('gI', vim.lsp.buf.implementation, '[G]oto [I]mplementation')

  -- See `:help K` for why this keymap
  nmap('K', vim.lsp.buf.hover, 'Hover Documentation')
  imap('<C-k>', vim.lsp.buf.signature_help, 'Signature help')

  -- Lesser used LSP functionality
  nmap('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

  local move = require("nvim-next.move")
  local on_jump = function(_, jump_bufnr)
    vim.diagnostic.open_float({
      bufnr = jump_bufnr,
      scope = 'cursor',
      focus = false,
    })
  end

  local prev_diagnostic, next_diagnostic = move.make_repeatable_pair(
    function() vim.diagnostic.jump({ count = -1, on_jump = on_jump }) end,
    function() vim.diagnostic.jump({ count = 1, on_jump = on_jump }) end
  )
  local prev_warning, next_warning = move.make_repeatable_pair(
    function() vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.WARN, on_jump = on_jump }) end,
    function() vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.WARN, on_jump = on_jump }) end
  )
  local prev_error, next_error = move.make_repeatable_pair(
    function() vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR, on_jump = on_jump }) end,
    function() vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR, on_jump = on_jump }) end
  )

  vim.keymap.set("n", "[d", prev_diagnostic, { desc = "prev diagnostic" })
  vim.keymap.set("n", "]d", next_diagnostic, { desc = "next diagnostic" })
  vim.keymap.set("n", "[w", prev_warning, { desc = "prev warning" })
  vim.keymap.set("n", "]w", next_warning, { desc = "next warning" })
  vim.keymap.set("n", "[e", prev_error, { desc = "prev error" })
  vim.keymap.set("n", "]e", next_error, { desc = "next error" })

  -- Create a command `:Format` local to the LSP buffer
  vim.api.nvim_buf_create_user_command(bufnr, 'Format', function(_)
    if vim.bo[bufnr].filetype == 'python' then
      apply_ruff_source_actions(bufnr)
      vim.lsp.buf.format({
        bufnr = bufnr,
        filter = function(client)
          return client.name == 'ruff'
        end,
      })
      return
    end

    vim.lsp.buf.format({ bufnr = bufnr })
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
    { name = "DiagnosticSignInfo",  text = diagnostics.Information },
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

local function get_python_path(workspace)
  -- Use activated virtualenv.
  if vim.env.VIRTUAL_ENV then
    return vim.fs.joinpath(vim.env.VIRTUAL_ENV, 'bin', 'python')
  end

  -- Find and use virtualenv in workspace directory.
  for _, pattern in ipairs({ '*', '.*' }) do
    local match = vim.fn.glob(vim.fs.joinpath(workspace, pattern, 'pyvenv.cfg'))
    if match ~= '' then
      return vim.fs.joinpath(vim.fs.dirname(match), 'bin', 'python')
    end
  end
end

local root_files = {
  "pyproject.toml",
  ".venv",
  ".e",
  ".git",
}

local root_match = vim.fs.find(root_files, { upward = true })[1]
local root_dir = root_match and vim.fs.dirname(root_match) or vim.uv.cwd()
local python_path = get_python_path(root_dir)

local function first_executable(paths)
  for _, path in ipairs(paths) do
    if vim.fn.executable(path) == 1 then
      return path
    end
  end
end

local function get_ruff_cmd(workspace)
  local local_ruff = first_executable({
    vim.fs.joinpath(workspace, '.venv', 'bin', 'ruff'),
    vim.fs.joinpath(workspace, 'venv', 'bin', 'ruff'),
    vim.fs.joinpath(workspace, '.e', 'bin', 'ruff'),
  })
  if local_ruff then
    return { local_ruff, 'server' }
  end

  -- mason.nvim prepends its bin directory to PATH by default, so this usually
  -- resolves to Mason's ruff when no project-local ruff is available.
  local system_ruff = vim.fn.exepath('ruff')
  if system_ruff ~= '' then
    return { system_ruff, 'server' }
  end

  return { 'ruff', 'server' }
end

local mypy_namespace = vim.api.nvim_create_namespace('eclbg-mypy')
local mypy_running = {}

local function find_project_root(path)
  local start_dir = vim.fs.dirname(path)
  local match = vim.fs.find(root_files, { upward = true, path = start_dir })[1]
  return match and vim.fs.dirname(match) or vim.uv.cwd()
end

local function get_mypy_executable(workspace)
  local local_mypy = first_executable({
    vim.fs.joinpath(workspace, '.venv', 'bin', 'mypy'),
    vim.fs.joinpath(workspace, 'venv', 'bin', 'mypy'),
    vim.fs.joinpath(workspace, '.e', 'bin', 'mypy'),
  })
  if local_mypy then
    return local_mypy
  end

  return vim.fn.exepath('mypy')
end

local function parse_mypy_diagnostics(output, workspace, bufnr)
  local diagnostics = {}
  local current_file = vim.fs.normalize(vim.api.nvim_buf_get_name(bufnr))

  for line in vim.gsplit(output or '', '\n', { trimempty = true }) do
    local file, lnum, col, level, message = line:match('^(.-):(%d+):(%d+): (%a+): (.+)$')
    if not file then
      file, lnum, level, message = line:match('^(.-):(%d+): (%a+): (.+)$')
      col = '1'
    end

    if file then
      local absolute_file = file
      if not vim.startswith(file, '/') then
        absolute_file = vim.fs.joinpath(workspace, file)
      end
      absolute_file = vim.fs.normalize(absolute_file)

      if absolute_file == current_file then
        local severity = vim.diagnostic.severity.HINT
        if level == 'error' then
          severity = vim.diagnostic.severity.ERROR
        elseif level == 'warning' then
          severity = vim.diagnostic.severity.WARN
        elseif level == 'note' then
          severity = vim.diagnostic.severity.INFO
        end

        table.insert(diagnostics, {
          lnum = tonumber(lnum) - 1,
          col = math.max(tonumber(col) - 1, 0),
          severity = severity,
          source = 'mypy',
          message = message,
        })
      end
    end
  end

  return diagnostics
end

local function run_mypy(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()

  if vim.bo[bufnr].filetype ~= 'python' then
    vim.notify('Mypy: current buffer is not Python', vim.log.levels.WARN)
    return
  end

  local file = vim.api.nvim_buf_get_name(bufnr)
  if file == '' then
    vim.notify('Mypy: save the file before running mypy', vim.log.levels.WARN)
    return
  end

  if mypy_running[bufnr] then
    vim.notify('Mypy: already running for this buffer', vim.log.levels.WARN)
    return
  end

  local workspace = find_project_root(file)
  local mypy = get_mypy_executable(workspace)
  if mypy == '' then
    vim.notify('Mypy executable not found (project-local or PATH)', vim.log.levels.ERROR)
    return
  end

  local args = {
    mypy,
    '--show-column-numbers',
    '--hide-error-context',
    '--no-color-output',
    '--no-error-summary',
    file,
  }

  mypy_running[bufnr] = true
  local started_at = vim.uv.hrtime()
  vim.notify('Mypy: checking current buffer...', vim.log.levels.INFO)

  vim.system(args, { cwd = workspace, text = true }, function(result)
    vim.schedule(function()
      mypy_running[bufnr] = nil

      if not vim.api.nvim_buf_is_valid(bufnr) then
        return
      end

      local combined_output = (result.stdout or '') .. '\n' .. (result.stderr or '')
      local diagnostics = parse_mypy_diagnostics(combined_output, workspace, bufnr)
      vim.diagnostic.set(mypy_namespace, bufnr, diagnostics)
      local elapsed_ms = math.floor((vim.uv.hrtime() - started_at) / 1e6)

      if result.code == 0 then
        vim.notify(('Mypy: no issues (%d ms)'):format(elapsed_ms), vim.log.levels.INFO)
      else
        vim.notify(('Mypy: %d issue(s) in current buffer (%d ms)'):format(#diagnostics, elapsed_ms), vim.log.levels.WARN)
      end
    end)
  end)
end

-- Server configurations
-- Each server can have:
--   - settings: LSP server settings
--   - Any other lspconfig options (cmd, filetypes, root_dir, etc.)
local servers = {
  rust_analyzer = {},
  lua_ls = {
    settings = {
      Lua = {
        workspace = { checkThirdParty = false },
        telemetry = { enable = false },
      },
    },
  },
  pylsp = {
    settings = {
      pylsp = {
        plugins = {
          jedi = { environment = python_path },
          pycodestyle = { enabled = false },
          autopep8 = { enabled = false },
          yapf = { enabled = false },
          black = { enabled = false },
          ruff = {
            enabled = false,
          },
          pylsp_mypy = {
            enabled = false,
            overrides = { "--python-executable", python_path, true },
            report_progress = true,
            live_mode = false,
            dmypy = false,
          },
        },
      },
    },
  },
  ty = {
    cmd = { 'ty', 'server' },
    filetypes = { 'python' },
    root_markers = { 'pyproject.toml', '.git' },
  },
  ruff = {
    cmd = get_ruff_cmd(root_dir),
    on_new_config = function(new_config, new_root_dir)
      new_config.cmd = get_ruff_cmd(new_root_dir)
    end,
  },
  clangd = {
    cmd = { "/opt/homebrew/opt/llvm@18/bin/clangd" },
  },
}

-- Setup neovim lua configuration
require('neodev').setup()

-- nvim-cmp supports additional completion capabilities, so broadcast that to servers
local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities = require('cmp_nvim_lsp').default_capabilities(capabilities)

-- Ensure the servers above are installed
local mason_lspconfig = require('mason-lspconfig')
local mason_mappings = mason_lspconfig.get_mappings and mason_lspconfig.get_mappings() or
    require('mason-lspconfig.mappings.server')
local lspconfig_to_package = mason_mappings.lspconfig_to_package or mason_mappings.lspconfig_to_mason or mason_mappings
local ensure_installed = vim.tbl_filter(function(server_name)
  return lspconfig_to_package[server_name] ~= nil
end, vim.tbl_keys(servers))

mason_lspconfig.setup {
  ensure_installed = ensure_installed,
  automatic_enable = false,
}

local enabled_servers = {
  'rust_analyzer',
  'lua_ls',
  'ty',
  'ruff',
  'clangd',
}

for _, server_name in ipairs(enabled_servers) do
  local server_opts = servers[server_name]
  local opts = vim.tbl_deep_extend("force", {
    capabilities = capabilities,
    on_attach = on_attach,
  }, server_opts)

  vim.lsp.config(server_name, opts)
  vim.lsp.enable(server_name)
end

vim.api.nvim_create_user_command('Mypy', function()
  run_mypy(vim.api.nvim_get_current_buf())
end, { desc = 'Run mypy for current Python buffer and publish diagnostics' })

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'python',
  callback = function(event)
    vim.keymap.set('n', '<leader>lm', function()
      run_mypy(event.buf)
    end, { buffer = event.buf, desc = 'LSP: Run [M]ypy' })
  end,
})
