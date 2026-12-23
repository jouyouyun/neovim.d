local map = vim.keymap.set
local opts = { noremap = true, silent = true }
-- Quickfix jumps are not silenced so E42 (empty quickfix) stays visible.
local qf_opts = { noremap = true, silent = false }

map('n', '<leader>w', '<cmd>write!<cr>', opts)
vim.api.nvim_create_user_command('W', function()
  local filename = vim.api.nvim_buf_get_name(0)
  if filename == '' or vim.bo.buftype ~= '' then
    vim.notify('W requires a normal buffer with a filename', vim.log.levels.ERROR)
    return
  end
  vim.cmd('write !sudo tee -- ' .. vim.fn.shellescape(filename, true) .. ' > /dev/null')
  if vim.v.shell_error ~= 0 then
    vim.notify('Privileged write failed; buffer edits are still unsaved', vim.log.levels.ERROR)
    return
  end
  local cursor = vim.api.nvim_win_get_cursor(0)
  vim.cmd('edit!')
  vim.api.nvim_win_set_cursor(0, cursor)
end, { desc = 'Write current file using sudo' })
map('n', '<leader>W', '<cmd>W<cr>', opts)
map('n', '<leader>q', '<cmd>bdelete<cr>', opts)
map('n', '<leader>Q', '<cmd>qa!<cr>', opts)
map('n', 'H', '0', opts)
map('n', 'L', '$', opts)
map('n', 'K', '<C-b>', opts)
map('n', 'J', '<C-f>', opts)
map('n', '<leader>nl', function() vim.o.relativenumber = not vim.o.relativenumber; vim.o.number = not vim.o.number end, opts)
map('v', '<C-c>', '"+y', opts)
map('n', '<leader>yy', '"+yy', opts)
map('n', '<C-y>', '"+p', opts)
map('n', '<leader>tn', '<cmd>tabnew<cr>', opts)
map('n', '<leader>tp', '<cmd>tabprevious<cr>', opts)
map('n', '<leader>tc', '<cmd>tabclose<cr>', opts)
map('n', '<C-x>q', '<cmd>edit ~/buffer<cr>', opts)
map('n', '<C-x><C-x>', '<cmd>edit ~/buffer.md<cr>', opts)
map('n', '<leader>nw', '<C-w><C-w>', opts)
map('n', '<leader>lw', '<C-w>l', opts)
map('n', '<leader>hw', '<C-w>h', opts)
map('n', '<leader>kw', '<C-w>k', opts)
map('n', '<leader>jw', '<C-w>j', opts)
map('n', '<leader>sp', '<cmd>split<cr>', opts)
map('n', '<leader>vsp', '<cmd>vsplit<cr>', opts)
map('n', '<leader>ch', '<cmd>LspClangdSwitchSourceHeader<cr>', opts)
map('n', '<leader>vch', '<cmd>vsplit | LspClangdSwitchSourceHeader<cr>', opts)
map('n', '<leader>sch', '<cmd>split | LspClangdSwitchSourceHeader<cr>', opts)
map('n', '<C-\\>', function()
  local word = vim.fn.expand('<cword>')
  if vim.fn.executable('sdcv') == 1 then vim.fn.jobstart({ 'sdcv', word }, { detach = true }) else vim.notify('sdcv is not installed', vim.log.levels.WARN) end
end, opts)
map('n', '<leader>fl', '<cmd>NvimTreeToggle<cr>', opts)
map('n', '<leader>tl', '<cmd>AerialToggle<cr>', opts)
map('n', '<leader>/', '<cmd>Telescope live_grep<cr>', opts)
-- Send current Telescope results to quickfix, then ;n / ;p can jump them.
map('n', '<leader>sl', '<cmd>copen<cr>', opts)
map('n', '<leader>n', '<cmd>cnext<cr>', qf_opts)
map('n', '<leader>p', '<cmd>cprevious<cr>', qf_opts)
map('n', '<C-x><C-f>', '<cmd>Telescope find_files<cr>', opts)
map('n', '<C-x>b', '<cmd>Telescope buffers<cr>', opts)
map('n', '<C-x><C-b>', '<cmd>Telescope oldfiles<cr>', opts)
map('n', '<F3>', '<cmd>Telescope grep_string<cr>', opts)
map('n', '<leader>mp', '<cmd>RenderMarkdown toggle<cr>', opts)
-- Format on ';f': '<S-f>' would shadow the native F (backward find), because
-- terminals send Shift+f as the same bytes as 'F'.
map('n', '<leader>f', function() require('conform').format({ async = true, lsp_fallback = true }) end, opts)

local lsp = vim.lsp.buf
map('n', 'gd', lsp.definition, opts)
map('n', 'gD', lsp.declaration, opts)
map('n', 'gr', lsp.references, opts)
map('n', '<leader>lh', lsp.hover, opts)
map('n', '<leader>rn', lsp.rename, opts)
map('n', '<leader>ca', lsp.code_action, opts)
