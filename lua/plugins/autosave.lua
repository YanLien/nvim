if vim.g.auto_save == nil then
  vim.g.auto_save = true
end

local function save(event)
  local buf = event.buf
  local options = vim.bo[buf]
  if
    not vim.g.auto_save
    or not options.modified
    or options.buftype ~= ""
    or options.readonly
    or not options.modifiable
    or vim.api.nvim_buf_get_name(buf) == ""
  then
    return
  end

  local confirm = vim.o.confirm
  vim.o.confirm = false
  local ok, err = pcall(vim.api.nvim_buf_call, buf, function()
    vim.cmd.update({ mods = { silent = true } })
  end)
  vim.o.confirm = confirm
  if not ok then
    vim.notify("Auto-save failed: " .. tostring(err), vim.log.levels.WARN)
  end
end

vim.api.nvim_create_autocmd({ "InsertLeave", "TextChanged" }, {
  group = vim.api.nvim_create_augroup("AutoSave", { clear = true }),
  callback = save,
})

vim.api.nvim_create_user_command("ToggleAutoSave", function()
  vim.g.auto_save = not vim.g.auto_save
end, { desc = "Toggle automatic saving" })

return {}
