local function git_picker(source)
  return function()
    local cwd = require("config.git").root()
    if cwd then
      Snacks.picker[source]({ cwd = cwd })
    end
  end
end

local function selected_patch(items)
  table.sort(items, function(a, b)
    return a.idx < b.idx
  end)
  return table.concat(
    vim.tbl_map(function(item)
      return item.diff
    end, items),
    "\n"
  ) .. "\n"
end

local function stage(picker)
  local items = picker:selected({ fallback = true })
  local first = items[1]
  if not first then
    return
  end

  local function refresh()
    if not picker.closed then
      picker:refresh()
    end
  end
  local git = require("config.git")
  if first.status then
    local paths = {}
    for _, item in ipairs(items) do
      if item.status:sub(2, 2) ~= " " then
        paths[#paths + 1] = item.file
      end
    end
    if #paths > 0 then
      git.stage_files(first.cwd, paths, refresh)
    end
  else
    local hunks = {}
    for _, item in ipairs(items) do
      if item.staged == false and item.diff then
        hunks[#hunks + 1] = item
      elseif item.staged == nil then
        vim.notify("Open the working-tree diff to stage changes", vim.log.levels.WARN)
        return
      end
    end
    if #hunks > 0 then
      git.stage_patch(first.cwd, selected_patch(hunks), refresh)
    end
  end
end

local function discard_unstaged(picker)
  local items = picker:selected({ fallback = true })
  if #items == 0 then
    return
  end

  local function refresh()
    if not picker.closed then
      picker:refresh()
      vim.cmd.startinsert()
    end
  end

  local git = require("config.git")
  local cwd = items[1].cwd
  if items[1].status then
    local paths = {}
    for _, item in ipairs(items) do
      local status = item.status
      if status ~= "??" and status ~= "!!" and status:sub(2, 2) ~= " " then
        paths[#paths + 1] = item.file
      end
    end
    if #paths == 0 then
      vim.notify("No tracked files with unstaged changes selected", vim.log.levels.INFO)
      return
    end

    local message = #paths == 1 and ("Discard unstaged changes to %s?"):format(paths[1])
      or ("Discard unstaged changes to %d files?"):format(#paths)
    Snacks.picker.util.confirm(message, function()
      git.discard_unstaged(cwd, paths, refresh)
    end)
    return
  end

  for _, item in ipairs(items) do
    if item.staged then
      vim.notify("Selection includes a staged hunk. Select unstaged changes to discard.", vim.log.levels.WARN)
      return
    end
    if item.staged == nil or not item.diff then
      vim.notify("Open the working-tree diff to discard changes", vim.log.levels.WARN)
      return
    end
  end
  local patch = selected_patch(items)
  local message = #items == 1 and ("Discard selected change to %s?"):format(items[1].file)
    or ("Discard %d selected changes?"):format(#items)
  Snacks.picker.util.confirm(message, function()
    git.discard_patch(cwd, patch, refresh)
  end)
end

return {
  {
    "folke/snacks.nvim",
    keys = {
      { "<leader>,", false },
      { "<leader>/", false },
      { "<leader>:", false },
      { "<leader><space>", false },
      { "<leader>fb", false },
      { "<leader>fB", false },
      { "<leader>sd", false },
      { "<leader>sD", false },
      { "<leader>sl", false },
      { "<leader>sq", false },
      {
        "<leader>bs",
        function()
          Snacks.picker.buffers()
        end,
        desc = "Find buffers",
      },
      {
        "<leader>bS",
        function()
          Snacks.picker.buffers({ hidden = true, nofile = true })
        end,
        desc = "Find all buffers",
      },
      { "<leader>gd", git_picker("git_diff"), desc = "Review Git changes" },
      { "<leader>gs", git_picker("git_status"), desc = "Git Status" },
    },
    opts = function(_, opts)
      for _, item in ipairs(opts.dashboard.preset.keys) do
        if item.key == "g" and item.desc == "Find Text" then
          item.key = "t"
        end
      end

      local review_keys = {
        ["<leader>ga"] = { "git_stage_selected", mode = "n", desc = "Stage selected change" },
        ["<leader>gr"] = { "git_discard_unstaged", mode = "n", desc = "Discard unstaged changes" },
      }
      local review_source = {
        win = {
          input = {
            keys = vim.tbl_extend("force", review_keys, {
              ["<Tab>"] = { "select_and_next", mode = { "n", "i" } },
              ["<c-r>"] = false,
            }),
          },
          list = { keys = review_keys },
        },
      }
      local window_keys = {
        ["<leader>ws"] = { "edit_split", mode = "n" },
        ["<leader>wv"] = { "edit_vsplit", mode = "n" },
        ["<leader>wd"] = { "cancel", mode = "n" },
        ["<leader>wtt"] = { "edit_tab", mode = "n" },
      }
      return vim.tbl_deep_extend("force", opts, {
        picker = {
          actions = {
            git_stage_selected = stage,
            git_discard_unstaged = discard_unstaged,
            qflist = function(picker)
              require("snacks.picker.actions").qflist(picker)
              vim.cmd.cclose()
              vim.cmd("Trouble qflist open")
            end,
          },
          win = {
            input = { keys = vim.tbl_extend("force", window_keys, { ["<c-e>"] = { "cancel", mode = { "n", "i" } } }) },
            list = { keys = vim.tbl_extend("force", window_keys, { ["<c-e>"] = "cancel" }) },
          },
          sources = {
            git_diff = review_source,
            git_status = vim.tbl_deep_extend("force", review_source, {
              -- The fancy renderer can block input while building large diffs.
              previewers = { diff = { style = "syntax" } },
            }),
            projects = {
              win = {
                input = {
                  keys = {
                    ["<c-e>"] = { "cancel", mode = { "n", "i" } },
                    ["<m-e>"] = { { "tcd", "picker_explorer" }, mode = { "n", "i" }, desc = "Open project explorer" },
                  },
                },
              },
            },
          },
        },
      })
    end,
  },
  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        {
          mode = { "n", "x" },
          { "<leader>a", group = "AI" },
          { "<leader>m", group = "Markdown" },
          { "<leader>wt", group = "tabs" },
          { "<leader>y", group = "copy path" },
        },
      },
    },
  },
  {
    "folke/todo-comments.nvim",
    keys = {
      { "<leader>st", false },
      { "<leader>sT", false },
    },
  },
  {
    "stevearc/aerial.nvim",
    opts = {
      keymaps = {
        ["<C-e>"] = "actions.close",
        ["<C-n>"] = "actions.next",
        ["<C-p>"] = "actions.prev",
        ["<leader>ws"] = "actions.jump_split",
        ["<leader>wv"] = "actions.jump_vsplit",
        ["<leader>wd"] = "actions.close",
        ["g?"] = false,
      },
    },
  },
  {
    "akinsho/bufferline.nvim",
    keys = {
      { "<S-h>", false },
      { "<S-l>", false },
    },
  },
  {
    "rcarriga/nvim-dap-ui",
    opts = {
      floating = { mappings = { close = { "q", "<Esc>", "<C-e>" } } },
    },
  },
}
