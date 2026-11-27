-- [[ mini.nvim ]]
--  A collection of various small independent plugins/modules
return {
  'nvim-mini/mini.nvim',
  config = function()
    -- If a nerd font is available, load the icons module for pretty icons in various plugins.
    if vim.g.have_nerd_font then
      require('mini.icons').setup()
      -- Used for backwards compatibility with plugins that require `nvim-web-devicons` (e.g. telescope.nvim)
      MiniIcons.mock_nvim_web_devicons()
    end

    -- Better Around/Inside textobjects
    --
    -- Examples:
    --  - va)  - [V]isually select [A]round [)]paren
    --  - yiiq - [Y]ank [I]nside [I]+1 [Q]uote
    --  - ci'  - [C]hange [I]nside [']quote
    require('mini.ai').setup {
      -- NOTE: Avoid conflicts with the built-in incremental selection mappings on Neovim>=0.12 (see `:help treesitter-incremental-selection`)
      mappings = {
        around_next = 'aa',
        inside_next = 'ii',
      },
      n_lines = 500,
    }

    -- Add/delete/replace surroundings (brackets, quotes, etc.)
    --
    -- - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
    -- - sd'   - [S]urround [D]elete [']quotes
    -- - sr)'  - [S]urround [R]eplace [)] [']
    require('mini.surround').setup()

    -- Move lines/selections around
    --
    -- - <M-j>/<M-k> - move line or selection down/up
    -- - <M-h>/<M-l> - move left/right (reindents in linewise mode)
    require('mini.move').setup()

    -- Simple and easy statusline.
    --  You could remove this setup call if you don't like it,
    --  and try some other statusline plugin
    local statusline = require 'mini.statusline'

    -- Project-relative path, shortened in the middle (macOS-style) when longer than
    -- max_ratio of the window width. See lua/config/short_path.lua.
    local function short_path(max_ratio)
      local path = vim.api.nvim_buf_get_name(0):gsub('^oil://', '')
      if path == '' then return '[No Name]' end
      path = vim.fn.fnamemodify(path, ':~:.')
      return require 'config.short_path'(path, math.floor(vim.api.nvim_win_get_width(0) * max_ratio))
    end

    -- Loud macro-recording badge. `showmode` is off, so Neovim's own
    -- "recording @q" message never shows; this replaces it in the statusline.
    local function set_rec_hl() vim.api.nvim_set_hl(0, 'MacroRecording', { fg = '#1d2021', bg = '#ea6962', bold = true }) end
    set_rec_hl()
    vim.api.nvim_create_autocmd('ColorScheme', { callback = set_rec_hl })
    vim.api.nvim_create_autocmd('RecordingEnter', { callback = function() vim.cmd.redrawstatus { bang = true } end })
    -- reg_recording() is still set during RecordingLeave, so redraw on the next tick
    vim.api.nvim_create_autocmd('RecordingLeave', {
      callback = function() vim.schedule(function() vim.cmd.redrawstatus { bang = true } end) end,
    })

    local function section_recording()
      local reg = vim.fn.reg_recording()
      return reg == '' and '' or ('● REC @' .. reg)
    end

    -- Minimal layout: mode | REC | file path ............ diagnostics  line:col
    statusline.setup {
      use_icons = vim.g.have_nerd_font,
      content = {
        active = function()
          local mode, mode_hl = statusline.section_mode { trunc_width = 9999 } -- always the short form (N, I, V...)
          local diagnostics = statusline.section_diagnostics { trunc_width = 75 }
          return statusline.combine_groups {
            { hl = mode_hl, strings = { mode } },
            { hl = 'MacroRecording', strings = { section_recording() } },
            { hl = 'MiniStatuslineFilename', strings = { short_path(0.5):gsub('%%', '%%%%') .. '%m%r' } },
            '%=', -- End left alignment
            { hl = 'MiniStatuslineFilename', strings = { diagnostics, '%l:%v' } },
          }
        end,
        inactive = function() return '%#MiniStatuslineInactive#%t%m%r%=' end,
      },
    }

    -- ... and there is more!
    --  Check out: https://github.com/nvim-mini/mini.nvim
  end,
}
