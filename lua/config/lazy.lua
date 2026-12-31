local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    'git', 'clone', '--filter=blob:none', '--branch=stable',
    'https://github.com/folke/lazy.nvim.git', lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup({
  { 'nvim-lua/plenary.nvim', lazy = true },
  { 'nvim-tree/nvim-web-devicons', lazy = true },
  {
    'MeanderingProgrammer/render-markdown.nvim',
    ft = { 'markdown' },
    dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' },
    opts = {},
  },
  {
    'nvim-telescope/telescope.nvim',
    cmd = 'Telescope',
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = { defaults = { layout_strategy = 'horizontal', sorting_strategy = 'ascending' } },
  },
  {
    'nvim-tree/nvim-tree.lua',
    cmd = { 'NvimTreeToggle', 'NvimTreeFindFileToggle' },
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    opts = { view = { width = 32, side = 'right' }, renderer = { icons = { show = { file = true, folder = true, folder_arrow = true } } }, filters = { dotfiles = false } },
  },
  {
    'stevearc/aerial.nvim',
    cmd = 'AerialToggle',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    opts = { layout = { default_direction = 'right', max_width = { 32, 0.2 } }, show_guides = true },
  },
  { 'nvim-lualine/lualine.nvim', event = 'VeryLazy', dependencies = { 'nvim-tree/nvim-web-devicons' }, opts = { options = { globalstatus = true, theme = 'auto' }, extensions = { 'nvim-tree', 'quickfix' } } },
  {
    'lewis6991/gitsigns.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    opts = { auto_attach = false },
    config = function(_, opts)
      local gitsigns = require('gitsigns')
      gitsigns.setup(opts)
      vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufNewFile', 'BufFilePost', 'BufWritePost' }, {
        group = vim.api.nvim_create_augroup('user_gitsigns', { clear = true }),
        callback = function(args)
          if vim.b[args.buf].bigfile_options or vim.bo[args.buf].buftype ~= '' then return end
          gitsigns.attach({ bufnr = args.buf, trigger = args.event })
        end,
      })
    end,
  },
  { 'numToStr/Comment.nvim', event = 'VeryLazy', opts = {} },
  { 'echasnovski/mini.pairs', event = 'InsertEnter', opts = {} },
  { 'echasnovski/mini.ai', event = 'VeryLazy', opts = {} },
  -- Use 'gs' prefix: mini.surround maps bare 's' to <Nop> when its mappings
  -- start with 's', which disables the built-in substitute in normal and
  -- visual mode.
  {
    'echasnovski/mini.surround',
    event = 'VeryLazy',
    opts = {
      mappings = {
        add = 'gsa',
        delete = 'gsd',
        find = 'gsf',
        find_left = 'gsF',
        highlight = 'gsh',
        replace = 'gsr',
        suffix_last = 'l',
        suffix_next = 'n',
      },
    },
  },
  { 'mg979/vim-visual-multi', event = 'VeryLazy' },
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    config = function() require('config.treesitter').setup() end,
  },
  { 'windwp/nvim-ts-autotag', ft = { 'html', 'javascript', 'typescript', 'javascriptreact', 'typescriptreact', 'vue' }, opts = {} },
  {
    'HiPhish/rainbow-delimiters.nvim', event = 'FileType',
    config = function()
      local strategy = require('rainbow-delimiters').strategy
      vim.g.rainbow_delimiters = {
        blacklist = { 'bigfile' },
        strategy = { [''] = strategy.global, vim = strategy['local'] },
        query = { [''] = 'rainbow-delimiters', lua = 'rainbow-blocks' },
        priority = { [''] = 110, lua = 210 },
        highlight = { 'RainbowRed', 'RainbowYellow', 'RainbowBlue', 'RainbowGreen', 'RainbowCyan', 'RainbowViolet', 'RainbowOrange' },
      }
    end,
  },
  {
    'williamboman/mason.nvim', cmd = 'Mason', build = ':MasonUpdate', opts = {},
  },
  { 'williamboman/mason-lspconfig.nvim', dependencies = { 'williamboman/mason.nvim', 'neovim/nvim-lspconfig' } },
  {
    'neovim/nvim-lspconfig', event = { 'BufReadPre', 'BufNewFile' },
    dependencies = { 'williamboman/mason.nvim', 'williamboman/mason-lspconfig.nvim', 'hrsh7th/cmp-nvim-lsp' },
    config = function()
      local capabilities = require('cmp_nvim_lsp').default_capabilities()
      local servers = { 'clangd', 'gopls', 'pyright', 'ts_ls', 'rust_analyzer', 'lua_ls', 'emmet_language_server' }
      for _, server in ipairs(servers) do
        vim.lsp.config(server, { capabilities = capabilities })
        vim.lsp.enable(server)
      end
      local mason_servers = {
        { pkg = 'clangd', bin = 'clangd' },
        { pkg = 'gopls@v0.16.2', bin = 'gopls' },
        { pkg = 'pyright', bin = 'pyright-langserver', requires = 'npm' },
        { pkg = 'ts_ls', bin = 'typescript-language-server', requires = 'npm' },
        { pkg = 'rust_analyzer', bin = 'rust-analyzer' },
        { pkg = 'lua_ls', bin = 'lua-language-server' },
        { pkg = 'emmet_language_server', bin = 'emmet-language-server', requires = 'npm' },
      }
      local ensure_installed = {}
      for _, item in ipairs(mason_servers) do
        local installed = vim.fn.executable(item.bin) == 1
        local can_install = not item.requires or vim.fn.executable(item.requires) == 1
        if not installed and can_install then
          table.insert(ensure_installed, item.pkg)
        end
      end
      require('mason-lspconfig').setup({
        ensure_installed = ensure_installed,
      })
    end,
  },
  { 'hrsh7th/nvim-cmp', event = 'InsertEnter', dependencies = { 'hrsh7th/cmp-nvim-lsp', 'hrsh7th/cmp-buffer', 'hrsh7th/cmp-path', 'L3MON4D3/LuaSnip', 'saadparwaiz1/cmp_luasnip' }, config = function() require('config.cmp') end },
  { 'stevearc/conform.nvim', event = { 'BufReadPre', 'BufNewFile' }, opts = { formatters_by_ft = { c = { 'clang_format' }, cpp = { 'clang_format' }, go = { 'gofmt' }, python = { 'ruff_format' }, javascript = { 'prettier' }, typescript = { 'prettier' }, html = { 'prettier' }, css = { 'prettier' }, rust = { 'rustfmt' } }, format_on_save = nil } },
  {
    'olrtg/nvim-emmet',
    ft = { 'html', 'css', 'javascriptreact', 'typescriptreact', 'vue' },
    config = function()
      vim.keymap.set({ 'n', 'v' }, '<leader>xe', require('nvim-emmet').wrap_with_abbreviation, { desc = 'Wrap with Emmet abbreviation' })
    end,
  },
  { "editor-code-assistant/eca-nvim", dependencies = {"MunifTanjim/nui.nvim", "nvim-lua/plenary.nvim", "folke/snacks.nvim"}, opts = { debug = false, behavior = { auto_set_keymaps = true, auto_focus_sidebar = true }}},
}, { change_detection = { notify = false }, checker = { enabled = false }, install = { missing = true } })
