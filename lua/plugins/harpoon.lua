-- Mark a handful of files and jump between them instantly
-- See `:help harpoon` or https://github.com/ThePrimeagen/harpoon/tree/harpoon2
--
-- Quick reference:
--  <leader>a        add current file to the list
--  <C-e>            toggle the quick menu (edit lines to reorder/remove; saved on close)
--  <leader>1..4     jump to file 1..4
return {
  'ThePrimeagen/harpoon',
  branch = 'harpoon2',
  dependencies = { 'nvim-lua/plenary.nvim' },
  keys = {
    { '<leader>a', function() require('harpoon'):list():add() end, desc = 'Harpoon [A]dd file' },
    { '<C-e>', function()
      local harpoon = require 'harpoon'
      harpoon.ui:toggle_quick_menu(harpoon:list())
    end, desc = 'Harpoon quick menu' },
    { '<leader>1', function() require('harpoon'):list():select(1) end, desc = 'Harpoon file [1]' },
    { '<leader>2', function() require('harpoon'):list():select(2) end, desc = 'Harpoon file [2]' },
    { '<leader>3', function() require('harpoon'):list():select(3) end, desc = 'Harpoon file [3]' },
    { '<leader>4', function() require('harpoon'):list():select(4) end, desc = 'Harpoon file [4]' },
  },
  config = function()
    require('harpoon'):setup {
      settings = {
        save_on_toggle = true, -- apply menu edits on close, no :w needed
        sync_on_ui_close = true, -- write the list to disk when the menu closes
      },
    }
  end,
}
