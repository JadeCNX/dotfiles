-- Keep undo history when a file changed while it wasn't open in Neovim (replaces nvim-fundo).
-- Neovim drops the history in that case because the undo file's hash no longer matches the
-- file. So keep a copy of every saved file; on open, load that copy, read the undo file
-- against it, then put the disk content back as one undo step.
-- In-session reloads are already covered by 'undoreload'.

-- ponytail: copies are never pruned, so this dir only grows; add an age-based cleanup if it gets big
local snapshot_dir = vim.fn.stdpath("state") .. "/undo-snapshot"
local max_size = 1024 * 1024

local function snapshot_path(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  if vim.bo[buf].buftype ~= "" or not vim.bo[buf].undofile or name == "" then
    return
  end
  local stat = vim.uv.fs_stat(name)
  if not stat or stat.size > max_size then
    return
  end
  return snapshot_dir .. "/" .. vim.fn.fnamemodify(vim.fn.undofile(name), ":t"), name
end

local function set_lines_without_undo(buf, lines)
  local undolevels = vim.bo[buf].undolevels
  vim.bo[buf].undolevels = -1
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].undolevels = undolevels
end

vim.api.nvim_create_autocmd("BufWritePost", {
  group = vim.api.nvim_create_augroup("persistent_undo_save", { clear = true }),
  callback = function(ev)
    local snapshot, name = snapshot_path(ev.buf)
    if snapshot then
      vim.fn.mkdir(snapshot_dir, "p")
      vim.uv.fs_copyfile(name, snapshot)
    end
  end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
  group = vim.api.nvim_create_augroup("persistent_undo_restore", { clear = true }),
  callback = function(ev)
    local buf = ev.buf
    local snapshot, name = snapshot_path(buf)
    -- seq_last > 0 means Neovim loaded the undo file itself
    if not snapshot or vim.fn.undotree(buf).seq_last > 0 then
      return
    end
    local undofile = vim.fn.undofile(name)
    if vim.fn.filereadable(undofile) == 0 or vim.fn.filereadable(snapshot) == 0 then
      return
    end
    local current = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    local saved = vim.fn.readfile(snapshot)
    if vim.deep_equal(saved, current) then
      return
    end

    vim.api.nvim_buf_call(buf, function()
      local cursor = vim.api.nvim_win_get_cursor(0)
      set_lines_without_undo(buf, saved)
      vim.cmd("silent! rundo " .. vim.fn.fnameescape(undofile))
      if vim.fn.undotree(buf).seq_last > 0 then
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, current)
        vim.notify("Undo history restored", vim.log.levels.INFO)
      else
        set_lines_without_undo(buf, current)
      end
      vim.bo[buf].modified = false
      pcall(vim.api.nvim_win_set_cursor, 0, cursor)
    end)
  end,
})
