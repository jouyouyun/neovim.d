local cmp = require('cmp')
local luasnip = require('luasnip')

cmp.setup({
  snippet = { expand = function(args) luasnip.lsp_expand(args.body) end },
  mapping = cmp.mapping.preset.insert({
    ['<C-n>'] = cmp.mapping.select_next_item(),
    ['<C-p>'] = cmp.mapping.select_prev_item(),
    ['<C-Space>'] = cmp.mapping(function(fallback)
      if vim.bo.filetype == 'bigfile' then fallback() else cmp.complete() end
    end, { 'i' }),
    -- Confirm only an explicitly selected entry; otherwise pass <CR> through
    -- untouched so it cannot be executed twice (e.g. with mini.pairs).
    ['<CR>'] = cmp.mapping(function(fallback)
      if cmp.get_selected_entry() then
        cmp.confirm({ select = false })
      else
        fallback()
      end
    end),
    ['<Tab>'] = cmp.mapping(function(fallback) if cmp.visible() then cmp.select_next_item() elseif luasnip.expand_or_jumpable() then luasnip.expand_or_jump() else fallback() end end, { 'i', 's' }),
    ['<S-Tab>'] = cmp.mapping(function(fallback) if cmp.visible() then cmp.select_prev_item() elseif luasnip.jumpable(-1) then luasnip.jump(-1) else fallback() end end, { 'i', 's' }),
  }),
  sources = cmp.config.sources({ { name = 'nvim_lsp' }, { name = 'luasnip' }, { name = 'path' } }, { { name = 'buffer' } }),
})
cmp.setup.filetype('bigfile', { enabled = false, sources = {} })
