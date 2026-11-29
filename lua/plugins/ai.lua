local ai = require("config.ai")

local function hide_ai_session()
  vim.cmd.AIHideToggle()
end

return {
  {
    "saghen/blink.cmp",
    opts = {
      keymap = {
        ["<C-e>"] = {
          function(cmp)
            local suggestion = package.loaded["copilot.suggestion"]
            if suggestion and suggestion.is_visible() then
              suggestion.dismiss()
              cmp.cancel()
              return true
            end
          end,
          "cancel",
          "fallback",
        },
      },
    },
  },

  {
    "zbirenbaum/copilot.lua",
    event = "InsertEnter",
    opts = {
      suggestion = {
        enabled = true,
        auto_trigger = true,
        keymap = {
          accept = "<C-l>", -- Ctrl+l：接受整个建议（右手小指+食指）
          accept_line = "<C-j>", -- Ctrl+j：接受当前行
          accept_word = "<M-l>", -- Alt+l：接受一个单词
          next = "<M-]>", -- Alt+]：下一个建议
          prev = "<M-[>", -- Alt+[：上一个建议
          dismiss = false, -- 由 blink.cmp 的 Ctrl+e 统一处理
        },
      },
    },
    keys = {
      { "<leader>ai", "<cmd>Copilot toggle<cr>", desc = "Toggle Copilot inline suggestions" },
    },
  },

  {
    "coder/claudecode.nvim",
    cmd = { "ClaudeCode", "ClaudeCodeOpen", "ClaudeCodeFocus", "ClaudeCodeAdd", "ClaudeCodeSend", "ClaudeCodeTreeAdd" },
    opts = {
      terminal = {
        provider = "snacks",
        cwd_provider = function()
          return vim.b.ai_terminal_root or LazyVim.root()
        end,
        snacks_win_opts = {
          position = "float",
          border = "rounded",
          title = " Claude Code ",
          title_pos = "center",
          width = 0.8,
          height = 0.8,
          footer_keys = { "<C-[>", "<C-]>", "<C-q>" },
          keys = vim.tbl_extend("force", ai.switch_keys, {
            close_window = { "<leader>wd", hide_ai_session, desc = "Hide AI session" },
            hide_claude = { "<C-q>", hide_ai_session, mode = { "n", "t" }, desc = "Hide Claude Code" },
          }),
          on_win = ai.preserve_escape,
        },
      },
    },
    keys = {
      { "<leader>a", false, mode = { "n", "v" } },
      { "<leader>ac", false },
      { "<leader>af", false },
      { "<leader>ar", false },
      { "<leader>aC", false },
      { "<leader>ab", false },
      { "<leader>as", false, mode = "v" },
      { "<leader>as", false, ft = { "NvimTree", "neo-tree", "oil" } },
    },
  },
}
