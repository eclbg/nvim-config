return {
  'lewis6991/gitsigns.nvim',
  config = function()
    require('gitsigns').setup({
      signs = {
        add = { text = '+' },
        change = { text = '~' },
        delete = { text = '_' },
        topdelete = { text = '‾' },
        changedelete = { text = '~' },
      },
      on_attach = function(bufnr)
        local gs = package.loaded.gitsigns

        local function map(mode, l, r, opts)
          opts = opts or {}
          opts.buffer = bufnr
          vim.keymap.set(mode, l, r, opts)
        end

        -- Navigation (repeatable with nvim-next's ; and ,)
        local function hunk_jump(direction, diff_key)
          return function()
            if vim.wo.diff then
              vim.cmd.normal({ diff_key, bang = true })
            else
              gs.nav_hunk(direction)
            end
          end
        end
        local prev_hunk, next_hunk = require('nvim-next.move').make_repeatable_pair(
          hunk_jump('prev', '[c'),
          hunk_jump('next', ']c')
        )
        map('n', ']c', next_hunk, { desc = 'next hunk' })
        map('n', '[c', prev_hunk, { desc = 'prev hunk' })

        -- Actions
        map({ 'n', 'v' }, '<leader>hs', ':Gitsigns stage_hunk<CR>')
        map({ 'n', 'v' }, '<leader>hr', ':Gitsigns reset_hunk<CR>')
        map('n', '<leader>hS', gs.stage_buffer, { desc = ':Gitsigns stage_buffer<CR>'})
        map('n', '<leader>hu', gs.undo_stage_hunk, { desc = ':Gitsigns undo_stage_hunk<CR>'})
        map('n', '<leader>hR', gs.reset_buffer, { desc = ':Gitsigns reset_buffer<CR>'})
        map('n', '<leader>hb', function() gs.blame_line { full = true } end, { desc = ':Gitsigns blame_line<CR>'})
        map('n', '<leader>tb', gs.toggle_current_line_blame, { desc = ':Gitsigns toggle_current_line_blame<CR>'})
        map('n', '<leader>td', gs.toggle_deleted, { desc = ':Gitsigns toggle_deleted<CR>'})

        -- Text object
        map({ 'o', 'x' }, 'ih', ':<C-U>Gitsigns select_hunk<CR>')
      end
    })
  end
}
