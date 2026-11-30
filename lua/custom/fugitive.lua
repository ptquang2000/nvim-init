vim.api.nvim_create_autocmd("FileType", {
  pattern = "oil",
  callback = function()
    local ok, oil = pcall(require, "oil")
    if not ok or not oil.get_current_dir then
      return
    end
    local dir = oil.get_current_dir()
    if dir then
      vim.b.git_dir = vim.fn.FugitiveExtractGitDir(dir)
    end
  end,
})

local fetch_job_id = nil

vim.keymap.set("n", "<leader>gg", function()
  vim.cmd.Git()
  if fetch_job_id then
    vim.notify("Git fetch already running", vim.log.levels.INFO)
    return
  end
  local root = vim.fn.FugitiveWorkTree()
  if root == "" then
    return
  end
  fetch_job_id = vim.fn.jobstart({ "git", "-C", root, "fetch", "--all", "--prune", "--jobs=0" }, {
    on_exit = function(_, code)
      fetch_job_id = nil
      if code == 0 then
        vim.schedule(function()
          vim.fn.FugitiveDidChange(0)
        end)
        vim.notify("Git fetch completed", vim.log.levels.INFO)
      else
        vim.notify("Git fetch failed (exit code " .. code .. ")", vim.log.levels.WARN)
      end
    end,
  })
  if fetch_job_id <= 0 then
    fetch_job_id = nil
    vim.notify("Failed to start git fetch", vim.log.levels.ERROR)
  end
end, { desc = "[G]it Fetch" })
local function oil_target()
  local ok, oil = pcall(require, "oil")
  if not ok then
    return nil
  end
  local dir = oil.get_current_dir()
  local entry = oil.get_cursor_entry()
  if not dir then
    return nil
  end
  return vim.fs.normalize(entry and (dir .. entry.name) or dir)
end

-- Path of the git target: the oil entry under the cursor, or the current file.
local function git_target()
  local path
  if vim.bo.filetype == "oil" then
    path = oil_target()
  elseif vim.bo.filetype == "netrw" then
    path = vim.fn.expand("%:p")
  else
    path = vim.api.nvim_buf_get_name(0)
  end
  if not path or path == "" then
    path = vim.fn.getcwd()
  end
  return path
end

local function is_dir_buf()
  return vim.bo.filetype == "netrw" or
      vim.fn.isdirectory(vim.api.nvim_buf_get_name(0) or "") == 1
end

vim.keymap.set("n", "<leader>gL", function()
  local path = git_target()
  if vim.fn.isdirectory(path) == 1 then
    vim.cmd("G log")
  else
    vim.cmd("G log --follow -- " .. vim.fn.fnameescape(path))
  end
end, { desc = "[G]it [L]og" })
vim.keymap.set("n", "<leader>gl", function()
  local path = git_target()
  if vim.fn.isdirectory(path) == 1 then
    vim.cmd("G log --graph --oneline --decorate")
  else
    vim.cmd("G log --follow --graph --oneline --decorate -- " .. vim.fn.fnameescape(path))
  end
end, { desc = "[G]it [l]og Graph" })
vim.keymap.set("n", "<leader>gB", function()
  local path = git_target()
  if vim.fn.isdirectory(path) == 1 then
    vim.notify("Select a file to blame", vim.log.levels.INFO)
    return
  end
  vim.cmd("G blame -- " .. vim.fn.fnameescape(path))
end, { desc = "[G]it [B]lame" })
vim.keymap.set("n", "<leader>gm", function()
  local root = vim.fn.FugitiveWorkTree()
  if root == "" then
    vim.notify("Not a git repository", vim.log.levels.WARN)
    return
  end
  local parent = vim.fn
      .system("git -C " .. vim.fn.shellescape(root) .. " rev-parse --show-superproject-working-tree")
      :gsub("\n", "")
  if parent ~= "" then
    vim.api.nvim_feedkeys(
      ":Gcd " .. vim.fn.fnameescape(parent) .. " | Git submodule update --init --recursive",
      "n",
      false
    )
  else
    vim.api.nvim_feedkeys(":Git submodule update --init --recursive", "n", false)
  end
end, { desc = "[G]it [S]ubmodule Update" })
vim.keymap.set("n", "<leader>gd", function()
  local ft = vim.bo.filetype
  local prev, commit
  if ft == "fugitiveblame" or ft == "fugitive" or ft == "git" then
    commit = vim.fn.expand("<cword>")
    vim.cmd("close!")
    prev = commit .. "~1"
  else
    prev = "HEAD"
    commit = "."
  end
  if ft == "oil" then
    local path = git_target()
    if vim.fn.isdirectory(path) == 0 then
      vim.cmd("split " .. vim.fn.fnameescape(path))
      vim.cmd("Gvdiffsplit " .. prev)
      return
    end
  elseif not is_dir_buf() then
    vim.cmd("Gvdiffsplit " .. prev)
    return
  end
  local git_root = vim.fn.FugitiveWorkTree()
  if git_root == "" then
    vim.notify("Not a git repository", vim.log.levels.WARN)
    return
  end
  local result = vim.fn.FugitiveExecute({ "diff", "--name-only", prev, commit })
  if result.exit_status ~= 0 or #result.stdout == 0 then
    vim.notify("No changed files found", vim.log.levels.INFO)
    return
  end
  local qflist = {}
  for _, fname in ipairs(result.stdout) do
    if fname ~= "" then
      table.insert(qflist, { filename = git_root .. "/" .. fname, text = "changed in " .. commit })
    end
  end
  vim.fn.setqflist(qflist, "r")
  vim.cmd("copen")
end, { desc = "[G]it [D]iff Commit with Previous" })
