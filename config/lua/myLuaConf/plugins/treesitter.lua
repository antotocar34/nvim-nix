-- [[ Configure Treesitter ]]
-- nvim-treesitter (main branch) no longer has `nvim-treesitter.configs`:
-- highlighting is started per buffer with vim.treesitter.start, textobjects
-- are mapped by hand, and incremental selection uses Neovim's built-in an/in.
if nixCats('general.treesitter') then
  vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('myTreesitterStart', { clear = true }),
    callback = function(args)
      if pcall(vim.treesitter.start, args.buf) then
        -- keep regex highlighting alongside treesitter (was additional_vim_regex_highlighting)
        vim.bo[args.buf].syntax = 'ON'
      end
    end,
  })

  -- incremental selection (Neovim 0.12 v_an / v_in)
  vim.keymap.set('n', '<c-space>', 'van', { remap = true, desc = 'Select treesitter node' })
  vim.keymap.set('x', '<c-space>', 'an', { remap = true, desc = 'Expand treesitter selection' })
  vim.keymap.set('x', '<M-space>', 'in', { remap = true, desc = 'Shrink treesitter selection' })
end

return {
  {
    "nvim-treesitter",
    for_cat = 'general.treesitter',
    event = "DeferredUIEnter",
    load = function (name)
        vim.cmd.packadd(name)
        vim.cmd.packadd("nvim-treesitter-textobjects")
    end,
    after = function (plugin)
      require('nvim-treesitter-textobjects').setup {
        select = { lookahead = true },
        move = { set_jumps = true },
      }

      local select = require('nvim-treesitter-textobjects.select')
      for keys, query in pairs {
        ['aa'] = '@parameter.outer',
        ['ia'] = '@parameter.inner',
        ['af'] = '@function.outer',
        ['if'] = '@function.inner',
        ['ac'] = '@class.outer',
        ['ic'] = '@class.inner',
      } do
        vim.keymap.set({ 'x', 'o' }, keys, function()
          select.select_textobject(query, 'textobjects')
        end, { desc = 'Select ' .. query })
      end

      local move = require('nvim-treesitter-textobjects.move')
      for fn, maps in pairs {
        goto_next_start = { [']m'] = '@function.outer', [']]'] = '@class.outer' },
        goto_next_end = { [']M'] = '@function.outer', [']['] = '@class.outer' },
        goto_previous_start = { ['[m'] = '@function.outer', ['[['] = '@class.outer' },
        goto_previous_end = { ['[M'] = '@function.outer', ['[]'] = '@class.outer' },
      } do
        for keys, query in pairs(maps) do
          vim.keymap.set({ 'n', 'x', 'o' }, keys, function()
            move[fn](query, 'textobjects')
          end, { desc = fn .. ' ' .. query })
        end
      end

      local swap = require('nvim-treesitter-textobjects.swap')
      vim.keymap.set('n', '<leader>a', function() swap.swap_next('@parameter.inner') end,
        { desc = 'Swap next parameter' })
      vim.keymap.set('n', '<leader>A', function() swap.swap_previous('@parameter.inner') end,
        { desc = 'Swap previous parameter' })
    end,
  },
}
