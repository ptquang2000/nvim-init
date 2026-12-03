require("custom.remap")
require("custom.set")
require("custom.theme")
require("custom.lsp")
require("custom.blink")
require("custom.telescope")
require("custom.oil")
require("custom.treesitter")
require("custom.preview")
require("custom.windows")
require("custom.linux")
require("custom.macos")
require("custom.harpoon")
require("custom.fugitive")

vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("HighlightYank", {}),
  pattern = "*",
  callback = function()
    vim.hl.on_yank({
      higroup = "IncSearch",
      timeout = 40,
    })
  end,
})
