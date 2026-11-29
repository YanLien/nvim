-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local map = vim.keymap.set

map("n", "<leader>fs", function()
  Snacks.terminal.toggle(nil, {
    cwd = LazyVim.root(),
    count = 0, -- Reserve a separate session from the standard terminal keys, which use vim.v.count1.
    win = {
      position = "float",
      border = "rounded",
      title = " Shell ",
      title_pos = "center",
      keys = { close_window = { "<leader>wd", "hide", desc = "Hide Shell" } },
    },
  })
end, { desc = "Floating Shell (Root Dir)" })

-- Use the same list views regardless of which plugin populated a list.
map("n", "<leader>xd", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "<leader>xl", "<cmd>Trouble loclist toggle<cr>", { desc = "Location List (Trouble)" })
map("n", "<leader>xq", "<cmd>Trouble qflist toggle<cr>", { desc = "Quickfix List (Trouble)" })

map("n", "<leader>b[", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
map("n", "<leader>b]", "<cmd>bnext<cr>", { desc = "Next buffer" })

map("n", "<leader>ws", "<cmd>split<cr>", { desc = "Horizontal split" })
map("n", "<leader>wv", "<cmd>vsplit<cr>", { desc = "Vertical split" })
map("n", "<leader>wd", "<cmd>close<cr>", { desc = "Close current window" })
map("n", "<leader>wo", "<cmd>only<cr>", { desc = "Close other windows" })
map("n", "<leader>wh", "<cmd>wincmd h<cr>", { desc = "Focus left window" })
map("n", "<leader>wj", "<cmd>wincmd j<cr>", { desc = "Focus lower window" })
map("n", "<leader>wk", "<cmd>wincmd k<cr>", { desc = "Focus upper window" })
map("n", "<leader>wl", "<cmd>wincmd l<cr>", { desc = "Focus right window" })

map("n", "<leader>wtt", "<cmd>tabnew<cr>", { desc = "New tab" })
map("n", "<leader>wtd", "<cmd>tabclose<cr>", { desc = "Close current tab" })
map("n", "<leader>wto", "<cmd>tabonly<cr>", { desc = "Close other tabs" })
map("n", "<leader>wt[", "<cmd>tabprevious<cr>", { desc = "Previous tab" })
map("n", "<leader>wt]", "<cmd>tabnext<cr>", { desc = "Next tab" })
map("n", "<leader>wtf", "<cmd>tabfirst<cr>", { desc = "First tab" })
map("n", "<leader>wtl", "<cmd>tablast<cr>", { desc = "Last tab" })

-- Keep the old entry points usable while WhichKey shows the canonical keys.
local aliases = {
  ["<leader>-"] = "<leader>ws",
  ["<leader>|"] = "<leader>wv",
  ["<leader><space>"] = "<leader>ff",
  ["<leader>/"] = "<leader>sg",
  ["<leader>,"] = "<leader>bs",
  ["<leader>:"] = "<leader>sc",
  ["<leader>e"] = "<leader>fe",
  ["<leader>E"] = "<leader>fE",
  ["<leader>fb"] = "<leader>bs",
  ["<leader>fB"] = "<leader>bS",
  ["<leader>cd"] = "<leader>xd",
  ["<leader><tab><tab>"] = "<leader>wtt",
  ["<leader><tab>d"] = "<leader>wtd",
  ["<leader><tab>o"] = "<leader>wto",
  ["<leader><tab>["] = "<leader>wt[",
  ["<leader><tab>]"] = "<leader>wt]",
  ["<leader><tab>f"] = "<leader>wtf",
  ["<leader><tab>l"] = "<leader>wtl",
  ["<leader>aD"] = "<leader>gd",
  ["<leader>xQ"] = "<leader>xq",
  ["<leader>sq"] = "<leader>xq",
  ["<leader>xL"] = "<leader>xl",
  ["<leader>sl"] = "<leader>xl",
  ["<leader>sd"] = "<leader>xx",
  ["<leader>sD"] = "<leader>xX",
  ["<leader>st"] = "<leader>xt",
  ["<leader>sT"] = "<leader>xT",
  ["<leader>xS"] = "<leader>cs",
  ["<leader>uZ"] = "<leader>wm",
  H = "[b",
  L = "]b",
}
for lhs, rhs in pairs(aliases) do
  map("n", lhs, rhs, { remap = true, desc = "which_key_ignore" })
end

local function current_relative_path()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    vim.notify("No file path for current buffer", vim.log.levels.WARN)
    return nil
  end
  return vim.fn.fnamemodify(file, ":.")
end

-- 复制当前文件绝对路径
map("n", "<leader>yP", function()
  local path = vim.fn.expand("%:p")
  vim.fn.setreg("+", path)
  vim.notify("Copied path: " .. path)
end, { desc = "Copy absolute file path" })

-- 复制当前文件相对路径
map("n", "<leader>yp", function()
  local path = current_relative_path()
  if not path then
    return
  end
  vim.fn.setreg("+", path)
  vim.notify("Copied relative path: " .. path)
end, { desc = "Copy relative file path" })

-- 复制当前文件名
map("n", "<leader>yt", function()
  local path = vim.fn.expand("%:t")
  if path == "" then
    vim.notify("No file name for current buffer", vim.log.levels.WARN)
    return
  end
  vim.fn.setreg("+", path)
  vim.notify("Copied file name: " .. path)
end, { desc = "Copy file name" })

-- 复制当前文件所在目录
map("n", "<leader>yd", function()
  local path = vim.fn.expand("%:p:h")
  if path == "" then
    vim.notify("No file directory for current buffer", vim.log.levels.WARN)
    return
  end
  vim.fn.setreg("+", path)
  vim.notify("Copied file directory: " .. path)
end, { desc = "Copy file directory" })

-- 复制当前文件相对路径和行号
map("n", "<leader>yl", function()
  local path = current_relative_path()
  if not path then
    return
  end
  path = path .. ":" .. vim.fn.line(".")
  vim.fn.setreg("+", path)
  vim.notify("Copied relative path with line: " .. path)
end, { desc = "Copy relative path with line" })

-- 复制当前文件相对路径、行号和列号
map("n", "<leader>yL", function()
  local path = current_relative_path()
  if not path then
    return
  end
  path = path .. ":" .. vim.fn.line(".") .. ":" .. vim.fn.col(".")
  vim.fn.setreg("+", path)
  vim.notify("Copied relative path with line and column: " .. path)
end, { desc = "Copy relative path with line and column" })

-- 复制当前工作目录
map("n", "<leader>yw", function()
  local path = vim.fn.getcwd()
  vim.fn.setreg("+", path)
  vim.notify("Copied working directory: " .. path)
end, { desc = "Copy working directory" })
