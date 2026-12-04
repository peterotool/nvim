vim.pack.add {
  {
    src = 'https://github.com/obsidian-nvim/obsidian.nvim',
    version = vim.version.range '*',
  },
  'https://github.com/nvim-lua/plenary.nvim',
  -- [snacks.nvim] Picker backend (also set up in snacks.lua); added here so it is on the runtimepath before setup
  'https://github.com/folke/snacks.nvim',
}

require('obsidian').setup {
  legacy_commands = false,
  workspaces = {
    {
      name = 'brain',
      path = '~/Code/gists',
    },
  },
  -- [snacks.nvim] Use snacks.picker (replaced telescope); see lua/plugins/snacks.lua
  picker = {
    name = 'snacks.picker',
  },
  ui = {
    enable = false,
  },
  checkbox = {
    enabled = true,
    create_new = false,
  },
}

-- Vault-wide commands: available in any buffer (including a new empty one)
local function map(lhs, command, desc, buf)
  vim.keymap.set('n', lhs, '<cmd>' .. command .. '<CR>', {
    buffer = buf,
    silent = true,
    desc = desc,
  })
end

map('<leader>od', 'Obsidian today', 'Obsidian daily note')
map('<leader>oo', 'Obsidian open', 'Open in Obsidian')
-- map('<leader>oq', 'Obsidian quick_switch', 'Obsidian quick switch')
map('<leader>os', 'Obsidian search', 'Search Obsidian notes')
map('<leader>ot', 'Obsidian tags', 'Obsidian tags')

-- Note commands: only make sense inside a markdown note
local obsidian_group = vim.api.nvim_create_augroup('obsidian-markdown', { clear = true })

vim.api.nvim_create_autocmd('FileType', {
  group = obsidian_group,
  pattern = 'markdown',
  callback = function(args)
    if vim.bo[args.buf].buftype ~= '' then
      return
    end

    map('<leader>ob', 'Obsidian backlinks', 'Obsidian backlinks', args.buf)
    map('<leader>ol', 'Obsidian links', 'Obsidian note links', args.buf)
    -- map('<leader>ot', 'Obsidian template', 'Insert Obsidian template', args.buf)
    -- map('<leader>oT', 'Obsidian toc', 'Obsidian table of contents', args.buf)
  end,
})
