local M = {}

function M.root(path)
  local cwd = vim.fs.root(path or require("config.project")(), ".git")
  if not cwd then
    vim.notify("No Git working tree found", vim.log.levels.WARN)
  end
  return cwd
end

local function run(args, opts, on_done)
  vim.system(
    vim.list_extend({ "git", "--literal-pathspecs" }, args),
    opts,
    vim.schedule_wrap(function(result)
      if result.code ~= 0 then
        vim.notify(vim.trim(result.stderr), vim.log.levels.ERROR)
        return
      end
      on_done()
    end)
  )
end

function M.stage_files(cwd, paths, on_done)
  run(vim.list_extend({ "add", "--" }, paths), { cwd = cwd, text = true }, on_done)
end

function M.stage_patch(cwd, patch, on_done)
  run({ "apply", "--cached" }, { cwd = cwd, text = true, stdin = patch }, on_done)
end

function M.discard_patch(cwd, patch, on_done)
  run({ "apply", "--reverse" }, { cwd = cwd, text = true, stdin = patch }, function()
    on_done()
    vim.cmd.checktime()
  end)
end

function M.discard_unstaged(cwd, paths, on_done)
  run(vim.list_extend({ "restore", "--worktree", "--" }, paths), { cwd = cwd, text = true }, function()
    on_done()
    vim.cmd.checktime()
  end)
end

return M
