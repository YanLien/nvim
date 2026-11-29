-- lua/plugins/telescope.lua
local toggle_preview = {
  function(prompt_bufnr)
    require("telescope.actions.layout").toggle_preview(prompt_bufnr)
  end,
  type = "action",
  opts = { desc = "Toggle preview" },
}

local send_to_quickfix = {
  function(prompt_bufnr)
    local picker = require("telescope.actions.state").get_current_picker(prompt_bufnr)
    if not picker.manager or picker.manager:num_results() == 0 then
      return
    end
    require("telescope.actions").smart_send_to_qflist(prompt_bufnr)
    vim.cmd("Trouble qflist open")
  end,
  type = "action",
  opts = { desc = "Send selected or all results to Quickfix" },
}

return {
  "nvim-telescope/telescope.nvim",
  cmd = "Telescope",
  opts = {
    defaults = {
      mappings = {
        i = {
          ["<C-e>"] = "close",
          ["<C-s>"] = "select_horizontal",
          ["<C-x>"] = false,
          ["<C-b>"] = "preview_scrolling_up",
          ["<C-f>"] = "preview_scrolling_down",
          ["<C-u>"] = "results_scrolling_up",
          ["<C-d>"] = "results_scrolling_down",
          ["<C-k>"] = false,
          ["<M-p>"] = toggle_preview,
          ["<C-q>"] = send_to_quickfix,
          ["<M-q>"] = false,
        },
        n = {
          q = "close",
          ["<C-e>"] = "close",
          ["<C-n>"] = "move_selection_next",
          ["<C-p>"] = "move_selection_previous",
          ["<C-s>"] = "select_horizontal",
          ["<leader>ws"] = "select_horizontal",
          ["<leader>wv"] = "select_vertical",
          ["<leader>wd"] = "close",
          ["<leader>wtt"] = "select_tab",
          ["<C-x>"] = false,
          ["<C-b>"] = "preview_scrolling_up",
          ["<C-f>"] = "preview_scrolling_down",
          ["<C-u>"] = "results_scrolling_up",
          ["<C-d>"] = "results_scrolling_down",
          ["<C-k>"] = false,
          ["<M-p>"] = toggle_preview,
          ["<C-q>"] = send_to_quickfix,
          ["<M-q>"] = false,
        },
      },
      file_ignore_patterns = {},
      vimgrep_arguments = {
        "rg",
        "--no-heading",
        "--with-filename",
        "--line-number",
        "--column",
        "--smart-case",
        "--hidden",
        "--glob=!.git/",
      },
    },
    pickers = {
      find_files = {
        -- 这里的 hidden=true 允许搜索隐藏文件
        -- follow=true 会跟随符号链接
        find_command = { "rg", "--files", "--hidden", "--glob", "!**/.git/*" },
      },
    },
  },
}
