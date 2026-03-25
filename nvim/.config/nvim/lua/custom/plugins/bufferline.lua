return {
  'akinsho/bufferline.nvim',
  version = '*',
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  event = 'VeryLazy',
  opts = {
    options = {
      separator_style = 'slant',
      show_buffer_close_icons = true,
      show_close_icon = false,
      diagnostics = 'nvim_lsp', -- show LSP error/warn count on each buffer tab
      offsets = {
        {
          filetype = 'neo-tree',
          text = 'File Explorer',
          highlight = 'Directory',
          text_align = 'left',
        },
      },
    },
  },
  keys = {
    { '<Tab>', '<cmd>BufferLineCycleNext<CR>', desc = 'Next buffer' },
    { '<S-Tab>', '<cmd>BufferLineCyclePrev<CR>', desc = 'Previous buffer' },
    { '<leader>x', '<cmd>bdelete<CR>', desc = 'Close buffer' },
  },
}
