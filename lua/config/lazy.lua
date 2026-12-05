local override = vim.env.LAZY
local lazypath = override or vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
local entry = lazypath .. "/lua/lazy/init.lua"

if not vim.uv.fs_stat(entry) then
  if override then
    error("LAZY does not point to a lazy.nvim installation: " .. lazypath, 0)
  end
  if vim.fn.executable("git") ~= 1 then
    error("Cannot install lazy.nvim: git was not found in PATH", 0)
  end
  local output = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    error(
      ("Failed to install lazy.nvim in %s (git exit %d)\n%s"):format(lazypath, vim.v.shell_error, vim.trim(output)),
      0
    )
  end
  if not vim.uv.fs_stat(entry) then
    error("lazy.nvim installation is missing " .. entry, 0)
  end
end
vim.opt.rtp:prepend(lazypath)

vim.g.lazyvim_check_order = false
require("lazy").setup({
  spec = {
    -- add LazyVim and import its plugins
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },
    -- import/override with your plugins
    { import = "plugins" },
  },
  defaults = {
    -- By default, only LazyVim plugins will be lazy-loaded. Your custom plugins will load during startup.
    -- If you know what you're doing, you can set this to `true` to have all your custom plugins lazy-loaded by default.
    lazy = false,
    -- It's recommended to leave version=false for now, since a lot the plugin that support versioning,
    -- have outdated releases, which may break your Neovim install.
    version = false, -- always use the latest git commit
    -- version = "*", -- try installing the latest stable version for plugins that support semver
  },
  install = { colorscheme = { "tokyonight", "habamax" } },
  checker = { enabled = true }, -- automatically check for plugin updates
  performance = {
    rtp = {
      -- disable some rtp plugins
      disabled_plugins = {
        "gzip",
        -- "matchit",
        -- "matchparen",
        -- "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
