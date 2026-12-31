if vim.b.did_ftplugin then return end
vim.b.did_ftplugin = true
vim.opt_local.wrap = false
vim.opt_local.foldmethod = 'manual'
vim.b.undo_ftplugin = 'setlocal wrap< foldmethod<'
