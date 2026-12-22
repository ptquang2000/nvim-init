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

local function toggle_markdown()
  if require("livepreview").is_running() then
    vim.cmd("LivePreview close")
    return
  end
  -- The server root is the cwd, so "../" links work. A file outside the cwd
  -- is not reachable from there: serve its own directory.
  local file = vim.fs.normalize(vim.api.nvim_buf_get_name(0))
  local cwd = vim.fs.normalize(vim.fn.getcwd())
  require("livepreview.config").set({ dynamic_root = vim.fs.relpath(cwd, file) == nil })
  vim.cmd("LivePreview start")
end

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "markdown",
  callback = function(args)
    vim.keymap.set("n", "<F5>", toggle_markdown, {
      buffer = args.buf,
      desc = "[F5] Toggle Markdown preview",
    })
  end,
})
