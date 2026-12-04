-- https://github.com/folke/snacks.nvim
-- [[ Fuzzy Finder (files, lsp, etc) + image previews ]]
--
-- snacks.picker searches files, grep results, buffers, help, keymaps, LSP and more.
-- snacks.image renders real images (png, jpg, gif, svg…) in the picker preview
-- through the kitty graphics protocol (supported by Ghostty, also inside tmux
-- when `allow-passthrough` is enabled).
--
-- Useful keys inside a picker:
--  - Insert mode: <c-/> or <a-?> toggles help, <c-q> sends results to quickfix
--  - Normal mode: ? shows all picker keymaps
--
--  :checkhealth snacks   -> verify picker and image support

vim.pack.add { 'https://github.com/folke/snacks.nvim' }

-- Directories/files hidden from file and grep pickers.
-- `files` lists hidden and gitignored files (like the old `find_files { hidden, no_ignore }`),
-- so noisy folders are excluded explicitly here.
local exclude = {
  '.git',
  '.venv',
  'venv',
  '__pycache__',
  'node_modules',
  '.obsidian',
}

local grep_exclude = vim.list_extend(vim.deepcopy(exclude), {
  '.cache',
  'dist',
  'build',
  'target',
  '.DS_Store',
})

require('snacks').setup {
  picker = {
    enabled = true,
    -- Replace vim.ui.select (code actions, etc.) with the snacks picker
    ui_select = true,
    -- Always list on the left, preview on the right
    -- (snacks switches to 'vertical' below 120 columns unless this is fixed)
    layout = { preset = 'default' },
    sources = {
      files = {
        hidden = true,
        ignored = true,
        exclude = exclude,
      },
      grep = {
        hidden = true,
        exclude = grep_exclude,
      },
    },
  },
  -- Images only in picker previews; don't render images inside markdown documents
  image = {
    enabled = true,
    doc = { enabled = false },
  },
}

local picker = Snacks.picker

vim.keymap.set('n', '<leader>sh', picker.help, { desc = '[S]earch [H]elp' })
vim.keymap.set('n', '<leader>sk', picker.keymaps, { desc = '[S]earch [K]eymaps' })
vim.keymap.set('n', '<leader>sf', picker.files, { desc = '[S]earch [F]iles' })
vim.keymap.set('n', '<leader>ss', picker.pickers, { desc = '[S]earch [S]elect Picker' })
vim.keymap.set({ 'n', 'v' }, '<leader>sw', picker.grep_word, { desc = '[S]earch current [W]ord' })
vim.keymap.set('n', '<leader>sg', picker.grep, { desc = '[S]earch by [G]rep' })
vim.keymap.set('n', '<leader>sd', picker.diagnostics, { desc = '[S]earch [D]iagnostics' })
vim.keymap.set('n', '<leader>sr', picker.resume, { desc = '[S]earch [R]esume' })
vim.keymap.set('n', '<leader>s.', picker.recent, { desc = '[S]earch Recent Files ("." for repeat)' })
vim.keymap.set('n', '<leader>sc', picker.commands, { desc = '[S]earch [C]ommands' })
vim.keymap.set('n', '<leader><leader>', picker.buffers, { desc = '[ ] Find existing buffers' })

-- Fuzzy search lines in the current buffer
vim.keymap.set('n', '<leader>/', picker.lines, { desc = '[/] Fuzzily search in current buffer' })

-- Grep only in open buffers
vim.keymap.set('n', '<leader>s/', picker.grep_buffers, { desc = '[S]earch [/] in Open Files' })

-- Shortcut for searching your Neovim configuration files
vim.keymap.set('n', '<leader>sn', function()
  picker.files { cwd = vim.fn.stdpath 'config' }
end, { desc = '[S]earch [N]eovim files' })

-- Add picker-based LSP mappings when an LSP attaches to a buffer.
-- If you later switch picker plugins, this is where to update these mappings.
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('snacks-lsp-attach', { clear = true }),
  callback = function(event)
    local buf = event.buf

    -- Find references for the word under your cursor.
    vim.keymap.set('n', 'grr', picker.lsp_references, { buffer = buf, desc = '[G]oto [R]eferences' })

    -- Jump to the implementation of the word under your cursor.
    vim.keymap.set('n', 'gri', picker.lsp_implementations, { buffer = buf, desc = '[G]oto [I]mplementation' })

    -- Jump to the definition of the word under your cursor. To jump back, press <C-t>.
    vim.keymap.set('n', 'grd', picker.lsp_definitions, { buffer = buf, desc = '[G]oto [D]efinition' })

    -- Fuzzy find all the symbols in your current document.
    vim.keymap.set('n', 'gO', picker.lsp_symbols, { buffer = buf, desc = 'Open Document Symbols' })

    -- Fuzzy find all the symbols in your current workspace.
    vim.keymap.set('n', 'gW', picker.lsp_workspace_symbols, { buffer = buf, desc = 'Open Workspace Symbols' })

    -- Jump to the type of the word under your cursor.
    vim.keymap.set('n', 'grt', picker.lsp_type_definitions, { buffer = buf, desc = '[G]oto [T]ype Definition' })
  end,
})

-- Disable Neovim's global autocomplete inside the picker prompt.
-- The completion popup interferes with fuzzy searching and navigation.
-- This only affects the picker input; autocomplete remains enabled everywhere else.
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'snacks_picker_input',
  callback = function()
    vim.opt_local.autocomplete = false
  end,
})
