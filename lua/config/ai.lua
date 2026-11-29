local project_root = require("config.project")

local agents = {
  claude = { title = "Claude Code", resume = { "--resume" } },
  codex = { title = "Codex", resume = { "resume" } },
  copilot = { title = "GitHub Copilot", resume = { "--resume" } },
}
local sessions = {}
local next_id = 0
local activation = 0
local last_active
local hidden_session
local file_trees = { "NvimTree", "neo-tree", "oil" }

local switch_keys = {
  previous = {
    "<C-[>",
    function()
      vim.cmd.AIPrevious()
    end,
    mode = { "n", "t" },
    desc = "Previous AI session",
  },
  next = {
    "<C-]>",
    function()
      vim.cmd.AINext()
    end,
    mode = { "n", "t" },
    desc = "Next AI session",
  },
}

local function preserve_escape(window)
  local buf = window.buf
  -- Snacks sets the window's keymaps after on_win. Keep Ctrl+[ distinct from the legacy Esc byte.
  vim.schedule(function()
    if not vim.api.nvim_buf_is_valid(buf) then
      return
    end
    vim.api.nvim_buf_call(buf, function()
      for _, mode in ipairs({ "n", "t" }) do
        local mapping = vim.fn.maparg("<C-[>", mode, false, true)
        if mapping.buffer == 1 and mapping.desc == switch_keys.previous.desc then
          mapping.lhsrawalt = nil
          vim.fn.mapset(mode, false, mapping)
        end
      end
    end)
  end)
end

local function running(session)
  if not session or not vim.api.nvim_buf_is_valid(session.buf) then
    return false
  end
  local channel = vim.bo[session.buf].channel
  return channel > 0 and vim.fn.jobwait({ channel }, 0)[1] == -1
end

local function new_session(agent, root)
  next_id = next_id + 1
  return { id = next_id, agent = agent, root = root, used = 0 }
end

local function register(session, buf)
  session.buf = buf
  sessions[buf] = session
  vim.api.nvim_create_autocmd("BufWipeout", {
    buffer = buf,
    once = true,
    callback = function()
      sessions[buf] = nil
    end,
  })
  return session
end

local function integrated_claude()
  local provider = package.loaded["claudecode.terminal"]
  local buf = provider and provider.get_active_terminal_bufnr()
  if not buf then
    return
  end
  if sessions[buf] then
    return sessions[buf]
  end
  local terminal = vim.b[buf].snacks_terminal
  return register(new_session("claude", terminal and terminal.cwd or project_root()), buf)
end

local function current_session()
  local buf = vim.api.nvim_get_current_buf()
  if vim.bo[buf].filetype == "claudecode" then
    integrated_claude()
  end
  return sessions[buf]
end

local function recent_session(root)
  integrated_claude()
  local recent
  for _, session in pairs(sessions) do
    if (not root or session.root == root) and running(session) then
      if not recent or session.used > recent.used or (session.used == recent.used and session.id > recent.id) then
        recent = session
      end
    end
  end
  return recent
end

local function hide_session(session, tab)
  if session.terminal then
    if session.terminal:valid() then
      session.terminal:hide()
      return true
    end
    return false
  end
  return require("claudecode.terminal").hide_float(tab)
end

local function activate(session, previous, previous_tab)
  activation = activation + 1
  session.used = activation
  last_active = session
  if previous and previous ~= session then
    hide_session(previous, previous_tab)
  end
  return session
end

local function focus_session(session)
  if not running(session) then
    return
  end

  local previous = current_session()
  local previous_tab = vim.api.nvim_get_current_tabpage()
  if session.terminal then
    session.terminal:show():focus()
  else
    require("claudecode.terminal").open({ cwd = session.root })
  end
  return activate(session, previous, previous_tab)
end

local function open_claude(root, action)
  local previous = current_session()
  local previous_tab = vim.api.nvim_get_current_tabpage()
  local provider = require("claudecode.terminal")
  local args = agents.claude[action]
  provider.open({ cwd = root }, args and table.concat(args, " ") or nil)
  local session = integrated_claude()
  if running(session) then
    return activate(session, previous, previous_tab)
  end
end

local function start_session(agent, root, action)
  if agent == "claude" and not running(integrated_claude()) then
    return open_claude(root, action)
  end

  local profile = agents[agent]
  if vim.fn.executable(agent) == 0 then
    vim.notify(profile.title .. " CLI was not found in PATH", vim.log.levels.ERROR)
    return
  end

  local previous = current_session()
  local previous_tab = vim.api.nvim_get_current_tabpage()
  local session = new_session(agent, root)
  local title = profile.title .. " #" .. session.id
  local command = { agent }
  vim.list_extend(command, profile[action] or {})
  local function hide()
    vim.cmd.AIHideToggle()
  end
  local function paste_context()
    local draft = session.draft
    if draft then
      draft = draft:gsub("%c", function(char)
        return (char == "\n" or char == "\t") and char or ""
      end)
      if vim.api.nvim_paste(draft, false, -1) then
        session.draft = nil
      end
    end
  end

  local terminal = Snacks.terminal.open(command, {
    cwd = root,
    count = session.id + 1,
    win = {
      position = "float",
      border = "rounded",
      title = " " .. title .. " ",
      title_pos = "center",
      width = 0.8,
      height = 0.8,
      footer_keys = { "<C-[>", "<C-]>", "<M-p>", "<C-q>" },
      keys = vim.tbl_extend("force", switch_keys, {
        hide = { "<C-q>", hide, mode = { "n", "t" }, desc = "Hide " .. title },
        close_window = { "<leader>wd", hide, desc = "Hide AI session" },
        paste_context = { "<M-p>", paste_context, mode = "t", desc = "Paste AI context into the prompt" },
      }),
      on_win = preserve_escape,
      on_buf = function(window)
        vim.b[window.buf].ai_terminal_root = root
      end,
    },
  })
  session.terminal = terminal
  register(session, terminal.buf)
  return activate(session, previous, previous_tab)
end

local function toggle_hidden_session()
  local session = current_session()
  if session and hide_session(session, vim.api.nvim_get_current_tabpage()) then
    hidden_session = session
    return
  end
  session, hidden_session = hidden_session, nil
  if focus_session(session) then
    return
  end
  local recent = recent_session(project_root()) or recent_session()
  if not focus_session(recent) then
    vim.notify("No running AI sessions. Space a m opens the conversation menu.", vim.log.levels.INFO)
  end
end

local function live_sessions()
  integrated_claude()
  local live = {}
  for _, session in pairs(sessions) do
    if running(session) then
      live[#live + 1] = session
    end
  end
  table.sort(live, function(left, right)
    return left.id < right.id
  end)
  return live
end

local function cycle_session(offset)
  local live = live_sessions()
  if #live == 0 then
    vim.notify("No running AI sessions. Space a m opens the conversation menu.")
    return
  end
  local current = current_session()
  if #live == 1 and current == live[1] then
    vim.notify("Only one AI session is running. Space a m opens the conversation menu.")
    return
  end
  local anchor = current or last_active
  for index, session in ipairs(live) do
    if session == anchor then
      focus_session(live[(index - 1 + offset) % #live + 1])
      return
    end
  end
  focus_session(offset > 0 and live[1] or live[#live])
end

local function choose_conversation()
  local root = project_root()
  vim.ui.select({ "claude", "codex", "copilot" }, {
    prompt = "选择 AI 助手",
    format_item = function(agent)
      return agents[agent].title
    end,
  }, function(agent)
    if not agent then
      return
    end
    vim.ui.select({
      { label = "选择历史对话", action = "resume" },
      { label = "新建对话" },
    }, {
      prompt = agents[agent].title,
      format_item = function(item)
        return item.label
      end,
    }, function(item)
      if item then
        start_session(agent, root, item.action)
      end
    end)
  end)
end

local function choose_session()
  local live = live_sessions()
  if #live == 0 then
    vim.notify("No running AI sessions. Space a m opens the conversation menu.")
    return
  end
  vim.ui.select(live, {
    prompt = "Switch AI session",
    format_item = function(session)
      local cwd = vim.fn.fnamemodify(session.root, ":~")
      return ("%s #%d  %s"):format(agents[session.agent].title, session.id, cwd)
    end,
  }, function(session)
    if session and not focus_session(session) then
      vim.notify("That AI session has ended")
    end
  end)
end

local function add_context(selection)
  local root = project_root()
  local session = current_session() or recent_session(root)
  local target = session or last_active
  local agent = target and target.agent or "claude"
  local filetype = vim.bo.filetype
  local in_tree = vim.tbl_contains(file_trees, filetype)
  if not selection and not in_tree and (vim.bo.buftype ~= "" or vim.api.nvim_buf_get_name(0) == "") then
    vim.notify("No file to add as AI context", vim.log.levels.WARN)
    return
  end
  if agent == "claude" and not (session and session.terminal) then
    if in_tree and not selection then
      vim.cmd.ClaudeCodeTreeAdd()
    elseif selection then
      vim.cmd.ClaudeCodeSend()
    else
      vim.cmd("ClaudeCodeAdd %")
    end
    return
  end

  local file = vim.api.nvim_buf_get_name(0)
  if filetype == "neo-tree" and not selection then
    local state = require("neo-tree.sources.manager").get_state_for_window()
    local node = state and state.tree and state.tree:get_node()
    file = node and node.path or ""
  elseif vim.bo.buftype ~= "" then
    file = ""
  end
  if file == "" and not selection then
    vim.notify("No file to add as AI context", vim.log.levels.WARN)
    return
  end

  local context = "Read this path for context: " .. vim.inspect(file)
  if selection then
    local start = vim.fn.getpos("v")
    local finish = vim.fn.getpos(".")
    local lines = vim.fn.getregion(start, finish, { type = vim.fn.mode() })
    local path = file == "" and "[No Name]" or file
    local first, last = math.min(start[2], finish[2]), math.max(start[2], finish[2])
    context = ("Selection from %s, lines %d–%d:\n%s"):format(path, first, last, table.concat(lines, "\n"))
    vim.cmd([[execute "normal! \<Esc>"]])
  elseif vim.bo.modified then
    vim.notify("Save the file before asking the assistant to read the on-disk version", vim.log.levels.INFO)
  end

  session = focus_session(session) or start_session(agent, root)
  if not session then
    return
  end
  session.draft = session.draft and (session.draft .. "\n\n" .. context) or context
  vim.notify("Context ready. Press Alt+P at the prompt to paste it")
end

return {
  toggle_hidden_session = toggle_hidden_session,
  choose = choose_conversation,
  choose_running = choose_session,
  cycle = cycle_session,
  switch_keys = switch_keys,
  preserve_escape = preserve_escape,
  add_context = add_context,
}
