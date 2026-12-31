local M = {}
local pending = {}

local function error_message(message)
  vim.notify(message, vim.log.levels.ERROR)
end

local function write_options(buf)
  local bo = vim.bo[buf]
  return { bo.binary, bo.bomb, bo.endoffile, bo.endofline, bo.fileencoding, bo.fileformat, bo.fixendofline }
end

local function file_key(path)
  return vim.uv.fs_realpath(path) or vim.fs.normalize(path)
end

function M.write()
  local buf = vim.api.nvim_get_current_buf()
  local filename = vim.api.nvim_buf_get_name(buf)
  if filename == '' or vim.bo[buf].buftype ~= '' then
    return error_message('W requires a normal buffer with a filename')
  end
  local key = file_key(filename)
  if pending[key] then return error_message('A sudo write is already in progress for this file') end
  if vim.fn.executable('sudo') ~= 1 then return error_message('sudo is not installed') end

  local dir, err = vim.uv.fs_mkdtemp(vim.fn.tempname() .. '-XXXXXX')
  if not dir then return error_message(err) end
  local snapshot = dir .. '/buffer'
  local guard
  local function cleanup()
    vim.uv.fs_unlink(snapshot)
    vim.uv.fs_rmdir(dir)
    if guard then vim.api.nvim_del_autocmd(guard) end
    pending[key] = nil
  end

  -- Let Neovim serialize the buffer, including its encoding and line endings.
  local modified = vim.bo[buf].modified
  local ok, result = pcall(vim.api.nvim_cmd, {
    cmd = 'write',
    args = { snapshot }, magic = { file = false },
    mods = { noautocmd = true, keepalt = true, silent = true },
  }, { output = true })
  if vim.bo[buf].modified ~= modified then vim.bo[buf].modified = modified end
  if not ok or result:find(vim.fn.gettext(' CONVERSION ERROR'), 1, true) then
    cleanup()
    return error_message(result)
  end
  local tick = vim.api.nvim_buf_get_changedtick(buf)
  local format = write_options(buf)
  pending[key] = true
  guard = vim.api.nvim_create_autocmd({ 'BufWritePre', 'FileWritePre', 'FileAppendPre' }, {
    callback = function(args)
      if file_key(vim.fn.fnamemodify(args.file, ':p')) == key then
        error('Finish or cancel the pending sudo write before saving this file', 0)
      end
    end,
  })
  local split_ok, split_err = pcall(vim.cmd, 'botright 8new')
  if not split_ok then
    cleanup()
    return error_message(tostring(split_err))
  end
  local term = vim.api.nvim_get_current_buf()
  vim.bo[term].bufhidden = 'wipe'
  vim.keymap.set('n', 'q', '<cmd>bdelete!<cr>', { buffer = term, desc = 'Close sudo terminal' })

  local started, job = pcall(vim.fn.jobstart, {
    'sh', '-c', 'exec sudo -- tee -- "$2" < "$1" > /dev/null', 'sh', snapshot, filename,
  }, {
    term = true,
    on_exit = vim.schedule_wrap(function(_, status)
      cleanup()
      if vim.api.nvim_get_current_buf() == term then vim.cmd.stopinsert() end
      if status ~= 0 then
        return error_message(('Privileged write failed (exit %d); buffer edits are still unsaved'):format(status))
      end
      if vim.api.nvim_buf_is_valid(term) then vim.api.nvim_buf_delete(term, { force = true }) end
      if not vim.api.nvim_buf_is_loaded(buf) then return end
      if vim.api.nvim_buf_get_name(buf) ~= filename or vim.api.nvim_buf_get_changedtick(buf) ~= tick
        or not vim.deep_equal(write_options(buf), format) then
        return vim.notify('Saved the sudo write snapshot; later buffer changes were not saved', vim.log.levels.WARN)
      end
      vim.api.nvim_buf_call(buf, function()
        local view = vim.fn.winsaveview()
        vim.cmd.edit({ bang = true, mods = { keepalt = true } })
        vim.fn.winrestview(view)
      end)
    end),
  })
  if not started or job <= 0 then
    cleanup()
    vim.api.nvim_buf_delete(term, { force = true })
    return error_message('Could not start the sudo terminal: ' .. tostring(job))
  end
  vim.cmd.startinsert()
end

return M
