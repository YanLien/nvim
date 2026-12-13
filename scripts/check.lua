local function press(keys)
  vim.cmd.stopinsert()
  local input = vim.api.nvim_replace_termcodes(keys, true, false, true)
  vim.api.nvim_feedkeys(input, "mx", false)
end

local function wait_for(label, condition)
  assert(vim.wait(3000, condition), label)
end

local function git(root, ...)
  local command = vim.list_extend({ "git", "-C", root }, { ... })
  local result = vim.system(command, { text = true }):wait()
  assert(result.code == 0, result.stderr)
end

local function split_resize()
  press(" wv")
  assert(#vim.api.nvim_tabpage_list_wins(0) == 2, "Space w v did not open a split")
  local width = vim.api.nvim_win_get_width(0)
  press("<C-Right><C-Right>")
  assert(vim.api.nvim_win_get_width(0) > width, "Ctrl+Right did not widen the split")
  press("<C-Left><C-Left>")
  assert(vim.api.nvim_win_get_width(0) == width, "Ctrl+Left did not restore the split width")
  press(" wd")

  press(" ws")
  assert(#vim.api.nvim_tabpage_list_wins(0) == 2, "Space w s did not open a split")
  local height = vim.api.nvim_win_get_height(0)
  press("<C-Up><C-Up>")
  assert(vim.api.nvim_win_get_height(0) > height, "Ctrl+Up did not heighten the split")
  press("<C-Down><C-Down>")
  assert(vim.api.nvim_win_get_height(0) == height, "Ctrl+Down did not restore the split height")
  press(" wd")
  assert(#vim.api.nvim_tabpage_list_wins(0) == 1, "Space w d did not close the split")
  io.stdout:write("OK split resizing\n")
end

local function git_pickers()
  local cwd = vim.fn.getcwd()
  local editor = vim.api.nvim_get_current_win()
  local repo = cwd .. "/project"
  local file = repo .. "/example.txt"
  local initial = repo .. "/initial.txt"
  vim.fn.mkdir(repo)
  git(cwd, "init", "-q")
  git(repo, "init", "-q")
  vim.fn.writefile({ "staged" }, file)
  vim.fn.writefile({ "initial" }, initial)
  git(repo, "add", "example.txt", "initial.txt")
  git(repo, "-c", "user.name=Test", "-c", "user.email=test@example.test", "commit", "-qm", "initial")
  vim.fn.writefile({ "working" }, file)
  vim.cmd.edit(vim.fn.fnameescape(initial))
  assert(vim.fn.getcwd() == cwd, "The Git fixture must open from a different repository")

  press(" fe")
  local manager = require("neo-tree.sources.manager")
  wait_for("Neo-tree did not open the project's file tree", function()
    local state = manager.get_state_for_window()
    return state and state.name == "filesystem" and state.path == repo
  end)
  press(" ge")
  local tree
  wait_for("Space g e did not open Git status for the project's repository", function()
    tree = manager.get_state_for_window()
    return tree and tree.name == "git_status" and tree.path == repo
  end)

  for _, entry in ipairs({ { " gd", "git_diff" }, { " gs", "git_status" } }) do
    vim.api.nvim_set_current_win(tree.winid)
    press(entry[1])
    local picker
    wait_for(entry[1] .. " did not find the project file", function()
      picker = Snacks.picker.get({ source = entry[2], tab = false })[1]
      local item = picker and picker:current()
      return item and Snacks.picker.util.path(item) == file
    end)
    assert(picker:cwd() == repo, entry[1] .. " opened the wrong repository: " .. picker:cwd())
    if entry[2] == "git_status" then
      wait_for("Git status list did not open", function()
        return picker.list.win:valid()
      end)
      vim.api.nvim_set_current_win(picker.list.win.win)
      press("<CR>")
      wait_for("Enter did not open the Git status file", function()
        return picker.closed and vim.api.nvim_buf_get_name(0) == file
      end)
    else
      picker:close()
    end
  end
  vim.api.nvim_set_current_win(editor)
  io.stdout:write("OK Git pickers use the project repository\n")
  return repo
end

local function ai_session(repo)
  local original_select = vim.ui.select
  local menu_step = 0
  vim.ui.select = function(items, opts, callback)
    menu_step = menu_step + 1
    if menu_step == 1 then
      assert(vim.tbl_contains(items, "codex"), "Codex is missing from the assistant menu")
      callback("codex")
    else
      assert(opts.format_item(items[1]) == "选择历史对话", "The history option is missing")
      assert(opts.format_item(items[2]) == "新建对话", "The new conversation option is missing")
      callback(items[2])
    end
  end
  press(" am")
  vim.ui.select = original_select
  assert(menu_step == 2, "Space a m did not open both AI menus")

  local buf = vim.api.nvim_get_current_buf()
  local job = vim.bo[buf].channel
  assert(vim.b[buf].ai_terminal_root == repo, "The AI terminal used the wrong project")
  assert(job > 0 and vim.fn.jobwait({ job }, 0)[1] == -1, "The simulated CLI did not start")
  local hide = vim.fn.maparg("<C-Q>", "t", false, true)
  assert(hide.buffer == 1 and hide.callback, "Ctrl+Q is missing from the AI terminal")
  hide.callback()
  assert(vim.fn.bufwinid(buf) == -1, "Ctrl+Q did not hide the AI terminal")
  press(" ah")
  assert(vim.api.nvim_get_current_buf() == buf, "Space a h did not restore the same AI terminal")
  hide.callback()
  assert(vim.fn.jobstop(job) == 1, "Could not stop the simulated CLI")
  local status = vim.fn.jobwait({ job }, 1000)[1]
  assert(status >= 0 or status == -3, "The simulated CLI did not exit")
  io.stdout:write("OK AI conversation menu and terminal\n")
end

local function check()
  vim.o.more = false
  vim.o.columns = 120
  vim.o.lines = 40
  vim.opt.eventignore:append("InsertEnter")

  -- Use installed plugins and skip tool installation during the check.
  vim.opt.rtp:prepend(vim.env.LAZY)
  local lazy = require("lazy")
  local setup = lazy.setup
  lazy.setup = function(opts)
    opts.install.missing = false
    opts.checker.enabled = false
    opts.local_spec = false
    vim.list_extend(opts.spec, {
      {
        "nvim-treesitter/nvim-treesitter",
        opts = function(_, tree_opts)
          tree_opts.ensure_installed = {}
        end,
      },
      { "neovim/nvim-lspconfig", enabled = false },
    })
    return setup(opts)
  end
  dofile(vim.fn.stdpath("config") .. "/init.lua")

  vim.defer_fn(function()
    local ok, err = xpcall(function()
      if not vim.g.did_very_lazy then
        vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy" })
      end
      assert(vim.v.errmsg == "", vim.v.errmsg)
      assert(vim.g.colors_name and Snacks, "Neovim did not finish startup")
      io.stdout:write("OK Neovim startup\n")
      split_resize()
      local repo = git_pickers()
      ai_session(repo)
      assert(vim.v.errmsg == "", vim.v.errmsg)
    end, debug.traceback)
    if ok then
      vim.cmd("qa!")
    else
      io.stderr:write(err .. "\n")
      vim.cmd.cquit()
    end
  end, 0)
end

local ok, err = xpcall(check, debug.traceback)
if not ok then
  io.stderr:write(err .. "\n")
  vim.cmd.cquit()
end
