local opt = vim.opt

opt.history = 500
opt.autoread = true
opt.autochdir = true
opt.number = true
opt.relativenumber = false
opt.backspace = { 'eol', 'start', 'indent' }
opt.whichwrap:append('<,>,h,l')
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true
opt.showmatch = true
opt.errorbells = false
opt.visualbell = false
opt.timeoutlen = 500
opt.ttimeoutlen = 10
opt.foldcolumn = '1'
opt.wrap = true
opt.linebreak = true
-- 0 disables auto hard-wrap while typing; wrap/linebreak above still
-- soft-wrap the display.
opt.textwidth = 0
opt.autoindent = true
opt.smartindent = true
opt.expandtab = true
opt.shiftwidth = 4
opt.tabstop = 4
opt.softtabstop = -1
opt.numberwidth = 4
opt.signcolumn = 'yes'
opt.termguicolors = true
opt.mouse = 'i'
opt.cursorline = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.splitbelow = true
opt.splitright = true
opt.hidden = true
opt.swapfile = false
opt.backup = false
opt.writebackup = false
opt.undofile = true
opt.undodir = vim.fn.stdpath('state') .. '/undo'
opt.completeopt = { 'menu', 'menuone', 'noselect' }
opt.laststatus = 3
opt.wildmenu = true
opt.wildignore = { '*.o', '*~', '*.pyc', '.git/*', '.hg/*', '.svn/*' }
opt.fileencodings = { 'utf-8', 'gb18030', 'gbk', 'gb2312' }
opt.fileformats = { 'unix', 'dos', 'mac' }
opt.updatetime = 250
opt.colorcolumn = '100'
vim.cmd.colorscheme('desert')
