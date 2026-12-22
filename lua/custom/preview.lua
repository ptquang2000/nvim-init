local group = vim.api.nvim_create_augroup("custom-preview", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "typst",
  callback = function(args)
    vim.keymap.set("n", "<F5>", "<Plug>(preview-toggle)", {
      buffer = args.buf,
      desc = "[F5] Toggle Typst preview",
    })
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "markdown",
  callback = function(args)
    vim.keymap.set("n", "<F5>", "<cmd>RenderMarkdown buf_toggle<CR>", {
      buffer = args.buf,
      desc = "[F5] Toggle Markdown preview",
    })
  end,
})
