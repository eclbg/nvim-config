-- Review committed changes with fugitive's :G as if they were uncommitted.
--
-- :Review [rev]  Detach HEAD and move HEAD and the index back to the merge-base of HEAD and
--                [rev] (default: origin's default branch). Files on disk stay as committed, so
--                every change since then shows as unstaged in :G and buffers are real files.
--                `:Review HEAD~` reviews the last commit.
-- :ReviewEnd     Put HEAD, the index, and the branch back. Edits made during the review stay
--                as uncommitted changes. Quitting nvim does this too.

-- Repository where :Review started in this session, so quitting can end it even after a :cd.
local active_root

local function git(args, root)
  local out = vim.fn.systemlist(vim.list_extend({ "git", "-C", root or "." }, args))
  return vim.v.shell_error == 0, out
end

local function fail(msg)
  vim.notify("Review: " .. msg, vim.log.levels.ERROR)
end

local function state_path(root)
  local ok, out = git({ "rev-parse", "--path-format=absolute", "--git-path", "nvim-review" }, root)
  return ok and out[1] or nil
end

local function refresh()
  pcall(vim.fn["fugitive#DidChange"])
  vim.cmd("silent! checktime")
end

vim.api.nvim_create_user_command("Review", function(opts)
  local state = state_path()
  if not state then return fail("not in a git repository") end
  if vim.uv.fs_stat(state) then return fail("a review is already in progress; run :ReviewEnd") end

  local _, head = git({ "rev-parse", "HEAD" })
  head = head[1]
  if not git({ "diff", "--quiet", "HEAD" }) then
    return fail("uncommitted changes to tracked files; commit or stash them first")
  end

  local target = opts.args
  if target == "" then
    local ok, def = git({ "rev-parse", "--abbrev-ref", "origin/HEAD" })
    target = ok and def[1] or "origin/main"
  end
  local ok, base = git({ "merge-base", "HEAD", target })
  if not ok then return fail("no merge-base between HEAD and " .. target) end
  base = base[1]

  local _, branch = git({ "symbolic-ref", "--short", "-q", "HEAD" })
  local _, root = git({ "rev-parse", "--show-toplevel" })
  vim.fn.writefile({ head, branch[1] or "", base }, state)
  active_root = root[1]

  if not (git({ "checkout", "-q", "--detach" }) and git({ "reset", "-q", "--mixed", "-N", base })) then
    vim.fn.delete(state)
    return fail("git checkout/reset failed")
  end
  refresh()
  vim.notify(("Review: %s..%s (%s)"):format(base:sub(1, 8), head:sub(1, 8), target))
  vim.cmd("Git")
end, { nargs = "?", desc = "Review committed changes since a base in :G" })

-- Returns false when there is nothing to end or it could not be ended.
local function end_review(root)
  if not root then
    local ok, top = git({ "rev-parse", "--show-toplevel" })
    if not ok then return false end
    root = top[1]
  end
  local state = state_path(root)
  if not state or not vim.uv.fs_stat(state) then return false end
  local head, branch, base = unpack(vim.fn.readfile(state))

  local _, cur = git({ "rev-parse", "HEAD" }, root)
  if cur[1] ~= base then
    fail("HEAD moved during the review; fix it by hand. Original HEAD was " .. head)
    return false
  end

  -- Drop the intent-to-add entries first: they carry the empty blob's hash, so reset keeps
  -- them for committed empty files, which then show as staged deletions.
  local ita = vim.system({ "git", "diff", "--name-only", "-z", "--diff-filter=A" }, { cwd = root }):wait()
  if ita.stdout ~= "" then
    vim.system({ "git", "rm", "-q", "--cached", "--pathspec-from-file=-", "--pathspec-file-nul" },
      { cwd = root, stdin = ita.stdout }):wait()
  end
  if not git({ "reset", "-q", "--mixed", head }, root) then
    fail("git reset failed")
    return false
  end
  if branch ~= "" then
    local _, tip = git({ "rev-parse", "refs/heads/" .. branch }, root)
    if tip[1] == head then
      git({ "symbolic-ref", "HEAD", "refs/heads/" .. branch }, root)
    else
      vim.notify("Review: branch " .. branch .. " moved; leaving HEAD detached at " .. head,
        vim.log.levels.WARN)
    end
  end
  vim.fn.delete(state)
  if root == active_root then active_root = nil end
  return true
end

vim.api.nvim_create_user_command("ReviewEnd", function()
  local state = state_path()
  if not state or not vim.uv.fs_stat(state) then return fail("no review in progress") end
  if end_review() then
    refresh()
    vim.notify("Review ended")
  end
end, { desc = "Restore HEAD and index after :Review" })

vim.api.nvim_create_autocmd("VimLeavePre", {
  desc = "End a :Review before quitting",
  callback = function()
    if active_root then end_review(active_root) end
    end_review()
  end,
})
