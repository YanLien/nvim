-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("PluginListKeymaps", { clear = true }),
  pattern = { "lazy", "mason", "neotest-summary", "neotest-output-panel" },
  callback = function(event)
    local function map(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = event.buf, desc = desc })
    end
    map("<C-n>", "j", "Next item")
    map("<C-p>", "k", "Previous item")
    map("<C-e>", "<cmd>close<cr>", "Close plugin window")
  end,
})
