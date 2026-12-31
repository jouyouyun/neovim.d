local group = vim.api.nvim_create_augroup('user_config', { clear = true })

local bigfile_size = 3 * 1024 * 1024
vim.api.nvim_create_autocmd('BufReadPre', { group = group, callback = function(args)
  local buf = args.buf
  local stat = vim.uv.fs_stat(vim.api.nvim_buf_get_name(buf))
  local big = stat and stat.type == 'file' and stat.size > bigfile_size
  local saved = vim.b[buf].bigfile_options
  local bo = vim.bo[buf]
  if big then
    if not saved then vim.b[buf].bigfile_options = { undofile = bo.undofile, modeline = bo.modeline } end
    bo.undofile = false
    bo.modeline = false
  elseif saved then
    bo.undofile = saved.undofile
    bo.modeline = saved.modeline
    vim.b[buf].bigfile_options = nil
  end
end })

-- Registered before filetype detection: plugins never see the original type.
vim.api.nvim_create_autocmd('BufReadPost', { group = group, nested = true, callback = function(args)
  local buf = args.buf
  local bo = vim.bo[buf]
  if vim.b[buf].bigfile_options then
    if bo.filetype ~= '' and bo.filetype ~= 'bigfile' then
      vim.treesitter.stop(buf)
      for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do vim.lsp.buf_detach_client(buf, client.id) end
      local gitsigns = package.loaded.gitsigns
      if gitsigns then gitsigns.detach(buf) end
      local rainbow = package.loaded['rainbow-delimiters']
      if rainbow and rainbow.is_enabled(buf) then
        rainbow.disable(buf)
        vim.b[buf].bigfile_restore_rainbow = true
      end
      local markdown = package.loaded['render-markdown.api']
      if markdown and markdown.get(buf) then
        markdown.buf_disable()
        vim.b[buf].bigfile_restore_markdown = true
      end
    end
    vim.cmd.setfiletype('bigfile')
    if bo.filetype ~= 'bigfile' then bo.filetype = 'bigfile' end
  elseif bo.filetype == 'bigfile' then
    local ft, on_detect = vim.filetype.match({ buf = buf })
    if on_detect then on_detect(buf) end
    bo.filetype = ft or ''
    if vim.b[buf].bigfile_restore_rainbow then
      vim.b[buf].bigfile_restore_rainbow = nil
      require('rainbow-delimiters').enable(buf)
    end
    if vim.b[buf].bigfile_restore_markdown then
      vim.b[buf].bigfile_restore_markdown = nil
      require('render-markdown.api').buf_enable()
    end
  end
end })

vim.api.nvim_create_autocmd('BufReadPost', { group = group, callback = function(args)
  local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
  if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(args.buf) then vim.api.nvim_win_set_cursor(0, mark) end
end })

vim.api.nvim_create_autocmd('FileType', { group = group, pattern = { 'c', 'cpp' }, callback = function() vim.opt_local.expandtab = false; vim.opt_local.tabstop = 8; vim.opt_local.shiftwidth = 8 end })
vim.api.nvim_create_autocmd('FileType', { group = group, pattern = 'go', callback = function() vim.opt_local.expandtab = false; vim.opt_local.tabstop = 8; vim.opt_local.shiftwidth = 8 end })
vim.api.nvim_create_autocmd('FileType', { group = group, pattern = { 'html', 'css', 'javascript', 'typescript', 'javascriptreact', 'typescriptreact', 'vue', 'coffee' }, callback = function() vim.opt_local.expandtab = true; vim.opt_local.tabstop = 2; vim.opt_local.shiftwidth = 2 end })
vim.api.nvim_create_autocmd('FileType', { group = group, pattern = 'python', callback = function() vim.opt_local.expandtab = true; vim.opt_local.tabstop = 4; vim.opt_local.shiftwidth = 4 end })
vim.api.nvim_create_autocmd('FileType', { group = group, pattern = 'text', callback = function() vim.opt_local.expandtab = false; vim.opt_local.tabstop = 4; vim.opt_local.shiftwidth = 4 end })
vim.filetype.add({ extension = { MD = 'markdown', qml = 'qml' } })
