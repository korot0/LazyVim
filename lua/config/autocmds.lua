-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Auto save
local function autosave(ev)
  local buf = ev.buf
  if
    vim.bo[buf].buftype == ""
    and vim.bo[buf].modifiable
    and vim.bo[buf].modified
    and not vim.bo[buf].readonly
    and vim.api.nvim_buf_get_name(buf) ~= ""
  then
    local ok, err = pcall(vim.api.nvim_buf_call, buf, function()
      vim.cmd("silent update")
    end)
    if not ok then
      vim.notify("Autosave failed: " .. tostring(err), vim.log.levels.ERROR)
    end
  end
end

vim.api.nvim_create_autocmd({ "InsertLeave", "FocusLost", "BufLeave" }, {
  group = vim.api.nvim_create_augroup("config_autosave", { clear = true }),
  callback = autosave,
})

vim.keymap.set("n", "<Esc>", function()
  autosave({ buf = vim.api.nvim_get_current_buf() })
  vim.cmd("nohlsearch")
end, { desc = "Save and clear search highlights" })
