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
    -- 很多终端允许 OSC 52 写入剪贴板，却出于安全原因不响应读取请求。
    -- 为每个 selection 保留一份本地副本，避免普通 `p` 触发最长 10 秒的
    -- OSC 52 查询等待。外部剪贴板内容请使用终端自身的粘贴快捷键。
    local osc52 = require("vim.ui.clipboard.osc52")
    local selections = {
      ["+"] = { {}, "v" },
      ["*"] = { {}, "v" },
    }

    local function copy(reg)
      local osc52_copy = osc52.copy(reg)
      return function(lines, regtype)
        selections[reg] = { vim.deepcopy(lines), regtype }
        osc52_copy(lines)
      end
    end

    local function paste(reg)
      return function()
        return vim.deepcopy(selections[reg])
      end
    end

    vim.g.clipboard = {
      name = "OSC 52 (copy only)",
      copy = {
        ["+"] = copy("+"),
        ["*"] = copy("*"),
      },
      paste = {
        ["+"] = paste("+"),
        ["*"] = paste("*"),
      },
      cache_enabled = 0,
    }
  end
end

-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")

vim.opt.wildignore:remove(".git/")

vim.opt.clipboard = "unnamedplus"
