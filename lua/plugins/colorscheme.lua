-- [[ Colorscheme ]]
-- You can easily change to a different colorscheme.
-- Change the name of the colorscheme plugin below, and then
-- change the command in the config to whatever the name of that colorscheme is.
--
-- If you want to see what colorschemes are already installed, you can use `:Telescope colorscheme`.
return {
  'sainnhe/gruvbox-material',
  lazy = false,
  priority = 1000, -- Make sure to load this before all the other start plugins.
  config = function()
    -- Options must be set before loading the colorscheme.
    -- See `:help gruvbox-material-configuration` for all available options.
    vim.o.background = 'dark' -- 'dark' or 'light'
    vim.g.gruvbox_material_background = 'hard' -- 'hard', 'medium' or 'soft'
    vim.g.gruvbox_material_foreground = 'material' -- 'material', 'mix' or 'original'
    vim.g.gruvbox_material_enable_italic = false
    vim.g.gruvbox_material_disable_italic_comment = true -- Disable italics in comments
    vim.g.gruvbox_material_float_style = 'blend' -- Floats use the editor background; 'winborder' outlines them
    vim.g.gruvbox_material_better_performance = true
    vim.g.gruvbox_material_transparent_background = 2 -- 0 = off, 1 = editor, 2 = editor + statusline/tabline

    vim.cmd.colorscheme 'gruvbox-material'
  end,
}
