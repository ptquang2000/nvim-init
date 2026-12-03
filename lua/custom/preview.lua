vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("custom-typst-preview", { clear = true }),
  pattern = "typst",
  callback = function(args)
    vim.keymap.set("n", "<F5>", "<Plug>(preview-toggle)", {
      buffer = args.buf,
      desc = "[F5] Toggle Typst preview",
    })
  end,
})
