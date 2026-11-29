return {
  {
    "mason-org/mason.nvim",
    optional = true,
    opts = function(_, opts)
      -- The Rust and clangd extras both request codelldb.
      opts.ensure_installed = LazyVim.dedup(opts.ensure_installed or {})
    end,
  },
}
