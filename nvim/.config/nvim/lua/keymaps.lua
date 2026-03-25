-- [[ Basic Keymaps ]]
-- TODO: Things to add
-- 1. resize the panes in vim
--
--  See `:help vim.keymap.set()`

-- Clear highlights on search when pressing <Esc> in normal mode
--  See `:help hlsearch`
vim.keymap.set('n', '//', '<cmd>nohlsearch<CR>')

-- Diagnostic keymaps
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

vim.keymap.set('t', '<Esc><Esc>', ':q <CR>', { desc = 'Close tab' })

-- Keybinds to make split navigation easier.
vim.keymap.set('n', '<C-h>', '<cmd>:TmuxNavigateLeft<cr>')
vim.keymap.set('n', '<C-l>', '<cmd>:TmuxNavigateRight<cr>')
vim.keymap.set('n', '<C-j>', '<cmd>:TmuxNavigateDown<cr>')
vim.keymap.set('n', '<C-k>', '<cmd>:TmuxNavigateUp<cr>')

-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.hl.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Replace word under cursor with yanked text, preserving the yank register
vim.keymap.set('n', 'tw', function()
  local saved = vim.fn.getreg('"')
  local saved_type = vim.fn.getregtype('"')
  vim.cmd('normal! "_ciw' .. saved)
  vim.fn.setreg('"', saved, saved_type)
end, { desc = 'Replace word with yanked text' })

-- Highlight trailing spaces with a red background
vim.api.nvim_set_hl(0, 'TrailingSpace', { bg = '#ff4f4f' })
vim.fn.matchadd('TrailingSpace', [[\s\+$]])

-- Strip trailing whitespace before saving
vim.api.nvim_create_autocmd('BufWritePre', {
  desc = 'Remove trailing whitespace on save',
  group = vim.api.nvim_create_augroup('trailing-whitespace', { clear = true }),
  callback = function()
    local view = vim.fn.winsaveview()
    vim.cmd [[%s/\s\+$//e]]
    vim.fn.winrestview(view)
  end,
})

-- Zoom current pane in/out (toggle between full screen and equal layout)
local _zoomed = false
vim.keymap.set('n', 'Zz', function()
  if _zoomed then
    vim.cmd 'wincmd ='
    _zoomed = false
  else
    vim.cmd 'wincmd |'
    vim.cmd 'wincmd _'
    _zoomed = true
  end
end, { desc = 'Zoom current pane in/out' })

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
