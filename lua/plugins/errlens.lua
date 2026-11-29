return {
  -- 使用 trouble.nvim 替代
  {
    "folke/trouble.nvim",
    opts = {
      keys = {
        ["<c-n>"] = "next",
        ["<c-p>"] = "prev",
        ["<c-e>"] = "close",
        ["<a-p>"] = "toggle_preview",
        ["<leader>ws"] = "jump_split",
        ["<leader>wv"] = "jump_vsplit",
        ["<leader>wd"] = "close",
        P = false,
      },
      modes = {
        preview_float = {
          mode = "diagnostics",
          preview = {
            type = "float",
            relative = "editor",
            border = "rounded",
            title = "Preview",
            title_pos = "center",
            position = { 0, -2 },
            size = { width = 0.3, height = 0.3 },
            zindex = 200,
          },
        },
      },
    },
    cmd = "Trouble",
    keys = {
      {
        "<leader>xx",
        "<cmd>Trouble diagnostics toggle<cr>",
        desc = "诊断 (Trouble)",
      },
      {
        "<leader>xX",
        "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
        desc = "当前缓冲区诊断 (Trouble)",
      },
      {
        "<leader>cS",
        "<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
        desc = "LSP 定义/引用 (Trouble)",
      },
      { "<leader>xL", false },
      { "<leader>xQ", false },
      -- 快速跳转
      {
        "[q",
        function()
          if require("trouble").is_open("qflist") then
            require("trouble").prev({ mode = "qflist", skip_groups = true, jump = true })
          else
            local ok, err = pcall(vim.cmd.cprev)
            if not ok then
              vim.notify(err, vim.log.levels.ERROR)
            end
          end
        end,
        desc = "Previous Quickfix Item",
      },
      {
        "]q",
        function()
          if require("trouble").is_open("qflist") then
            require("trouble").next({ mode = "qflist", skip_groups = true, jump = true })
          else
            local ok, err = pcall(vim.cmd.cnext)
            if not ok then
              vim.notify(err, vim.log.levels.ERROR)
            end
          end
        end,
        desc = "Next Quickfix Item",
      },
    },
  },
}
