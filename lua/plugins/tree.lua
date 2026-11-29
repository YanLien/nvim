local function git_file(action)
  return function(state)
    local node = state.tree:get_node()
    if not node or node.type == "message" then
      return
    end

    local cwd = require("config.git").root(state.path)
    if not cwd then
      return
    end
    action(cwd, node, function()
      local events = require("neo-tree.events")
      events.fire_event(events.GIT_EVENT)
    end)
  end
end

local function toggle_git_status()
  local cwd = require("config.git").root()
  if not cwd then
    return
  end
  local state = require("neo-tree.sources.manager").get_state("git_status")
  require("neo-tree.command").execute({ source = "git_status", toggle = state.path == cwd, dir = cwd })
end

return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    keys = {
      { "<leader>e", false },
      { "<leader>E", false },
      { "<leader>ge", toggle_git_status, desc = "Git Explorer" },
      {
        "<leader>fe",
        function()
          require("neo-tree.command").execute({ source = "filesystem", toggle = true, dir = LazyVim.root() })
        end,
        desc = "Explorer NeoTree (Root Dir)",
      },
      {
        "<leader>fE",
        function()
          require("neo-tree.command").execute({ source = "filesystem", toggle = true, dir = vim.uv.cwd() })
        end,
        desc = "Explorer NeoTree (cwd)",
      },
    },
    opts = function(_, opts)
      local mappings = opts.window and opts.window.mappings or {}
      local defaults = require("neo-tree.defaults").window.mappings
      local function move(direction)
        return function()
          vim.cmd.normal({ args = { vim.v.count1 .. direction }, bang = true })
        end
      end
      opts.window = opts.window or {}
      opts.window.mappings = vim.tbl_extend("force", mappings, {
        ["<c-n>"] = { move("j"), desc = "Next item" },
        ["<c-p>"] = { move("k"), desc = "Previous item" },
        ["<c-e>"] = "close_window",
        ["<C-s>"] = "open_split",
        ["<c-v>"] = "open_vsplit",
        ["<leader>ws"] = "open_split",
        ["<leader>wv"] = "open_vsplit",
        ["<leader>wd"] = "close_window",
        ["<leader>wtt"] = "open_tabnew",
        ["<c-t>"] = "open_tabnew",
        ["<a-p>"] = mappings.P or defaults.P,
        ["<a-s>"] = mappings["<C-s>"] or defaults["<C-s>"],
        ["<leader>yP"] = mappings.Y,
        gx = mappings.O,
        zM = "close_all_nodes",
        zR = "expand_all_nodes",
        S = "none",
        s = "none",
        t = "none",
        P = "none",
        O = "none",
        Y = "none",
        z = "none",
      })
      return vim.tbl_deep_extend("force", opts, {
        git_status = {
          window = {
            mappings = {
              ["<leader>ga"] = {
                git_file(function(cwd, node, refresh)
                  local status = node.extra and node.extra.git_status
                  if not (type(status) == "string" and status:sub(2, 2) == ".") then
                    require("config.git").stage_files(cwd, { node:get_id() }, refresh)
                  end
                end),
                desc = "Stage selected file",
              },
              ["<leader>gr"] = {
                git_file(function(cwd, node, refresh)
                  local path = node:get_id()
                  require("neo-tree.ui.inputs").confirm(
                    "Discard unstaged changes to " .. node.name .. "?",
                    function(yes)
                      if yes then
                        require("config.git").discard_unstaged(cwd, { path }, refresh)
                      end
                    end
                  )
                end),
                desc = "Discard unstaged changes",
              },
              ga = "none",
              gr = "none",
            },
          },
        },
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "rust", "ron" } },
  },
}
