-- SSH 无法直接访问本机剪贴板时，通过终端的 OSC 52 复制。
-- 必须在 LazyVim/插件加载前设置，否则 clipboard provider 可能已被缓存。
-- 本机会继续使用 Neovim 自动检测到的 provider。
if vim.env.SSH_TTY or vim.env.SSH_CONNECTION then
  if vim.env.TMUX then
    -- tmux -w 会通过 OSC 52 写入本机剪贴板；save-buffer 只读 tmux
    -- 缓冲区，避免 OSC 52 读取在终端中等待超时。
    vim.g.clipboard = {
      name = "tmux clipboard",
      copy = {
        ["+"] = { "tmux", "load-buffer", "-w", "-" },
        ["*"] = { "tmux", "load-buffer", "-w", "-" },
      },
      paste = {
        ["+"] = { "tmux", "save-buffer", "-" },
        ["*"] = { "tmux", "save-buffer", "-" },
      },
      cache_enabled = 0,
    }
  else
    vim.g.clipboard = "osc52"
  end
end

-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")

vim.opt.wildignore:remove(".git/")

vim.opt.clipboard = "unnamedplus"
