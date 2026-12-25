return {
  'nvim-mini/mini.tabline',
  dependencies = {
    'nvim-tree/nvim-web-devicons', -- OPTIONAL: for file icons
    'folke/snacks.nvim', -- for closing buffers without closing windows
  },
  lazy = false,
  opts = {},
  keys = {
    { 'gT', '<Cmd>bprevious<CR>', desc = 'Previous buffer' },
    { 'gt', '<Cmd>bnext<CR>', desc = 'Next buffer' },
    { '<leader>cc', function() Snacks.bufdelete() end, desc = 'Close buffer' },
    { '<leader>ca', function() Snacks.bufdelete.other() end, desc = 'Close all buffers except current' },
  },
}
