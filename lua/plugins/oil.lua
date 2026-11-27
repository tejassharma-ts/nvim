-- Edit your filesystem like a normal Neovim buffer
-- See `:help oil` or https://github.com/stevearc/oil.nvim
--
-- Quick reference (press `g?` inside oil for the full list):
--  -         go to parent directory      <CR>   open file / enter directory
--  <C-s>     open in vertical split      <C-x>  open in horizontal split
--  <C-t>     open in new tab             <C-p>  preview file
--  q         close oil                   g.     toggle hidden files
--  Edit lines to rename/create/delete, then `:w` to apply.
return {
  'stevearc/oil.nvim',
  -- Lazy loading is not recommended because it is very tricky to make it work correctly in all situations.
  lazy = false,
  -- Icons come from mini.icons (set up in lua/plugins/mini.lua when vim.g.have_nerd_font is true)
  dependencies = { 'nvim-mini/mini.nvim' },
  keys = {
    { '-', '<CMD>Oil<CR>', desc = 'Open parent directory' },
  },
  ---@module 'oil'
  ---@type oil.SetupOpts
  opts = {
    -- Take over directory buffers (e.g. `nvim .` or `:e src/`)
    default_file_explorer = true,

    -- Send deleted files to the system trash instead of removing them permanently
    delete_to_trash = true,

    -- Don't ask for confirmation on simple edits (renames, creating files);
    -- deletes and moves across directories still prompt
    skip_confirm_for_simple_edits = true,

    -- Refresh automatically when files change on disk
    watch_for_changes = true,

    keymaps = {
      -- Keep <C-h>/<C-l> for window navigation (see lua/config/keymaps.lua)
      ['<C-h>'] = false,
      ['<C-l>'] = false,
      ['<C-x>'] = { 'actions.select', opts = { horizontal = true }, desc = 'Open in horizontal split' },
      ['<C-r>'] = 'actions.refresh',
      ['q'] = { 'actions.close', mode = 'n' },
    },

    view_options = {
      -- Show files and directories that start with "."
      show_hidden = true,
      -- Never show these, even when hidden files are shown
      is_always_hidden = function(name) return name == '..' or name == '.git' end,
      -- Sort file10 after file2, and ignore case
      natural_order = true,
      case_insensitive = true,
    },
  },
}
