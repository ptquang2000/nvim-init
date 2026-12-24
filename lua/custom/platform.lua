local M = {}

local popup_args = { "display-popup", "-w", "80%", "-h", "70%", "-E" }

if vim.fn.has("win32") == 1 then
  M.popup_name = "psmux"
  M.popup = vim.list_extend({ "psmux" }, popup_args)
  vim.list_extend(M.popup, {
    "pwsh",
    "-NoProfile",
    "-File",
    vim.fn.expand("$USERPROFILE") .. "/Documents/PowerShell/psmux-sessionizer.ps1",
  })
else
  M.popup_name = "tmux"
  M.popup = vim.list_extend({ "tmux" }, popup_args)
  table.insert(M.popup, vim.fn.expand("~/.config/tmux-sessionizer/scripts/tmux-sessionizer"))
end

return M
