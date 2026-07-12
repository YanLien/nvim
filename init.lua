-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")

vim.opt.wildignore:remove(".git/")

vim.opt.clipboard = "unnamedplus"

-- SSH 无法直接访问本机剪贴板时，通过终端的 OSC 52 复制。
-- 本机会使用 Neovim 自动检测到的 pbcopy/pbpaste provider。
if vim.env.SSH_TTY or vim.env.SSH_CONNECTION then
  vim.g.clipboard = {
    name = "OSC 52",
    copy = {
      ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
      ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
    },
    paste = {
      ["+"] = require("vim.ui.clipboard.osc52").paste("+"),
      ["*"] = require("vim.ui.clipboard.osc52").paste("*"),
    },
  }
end
