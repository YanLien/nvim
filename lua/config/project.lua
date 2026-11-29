return function()
  if vim.bo.filetype == "neo-tree" then
    local state = require("neo-tree.sources.manager").get_state_for_window()
    if state and state.path and state.path ~= "" then
      return state.path
    end
  end
  local terminal = vim.b.snacks_terminal
  return vim.b.ai_terminal_root or (terminal and terminal.cwd) or LazyVim.root()
end
