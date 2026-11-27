-- Keymaps & basic autocommands

-- [[ Basic Keymaps ]]
--  See `:help vim.keymap.set()`

-- Clear highlights on search when pressing <Esc> in normal mode
--  See `:help hlsearch`
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Diagnostic Config & Keymaps
--  See `:help vim.diagnostic.Opts`
vim.diagnostic.config {
  update_in_insert = false,
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = { min = vim.diagnostic.severity.WARN } },

  -- Japanese symbols in the sign column: 誤 (error), 警 (warning), 情 (info), 示 (hint)
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = '誤',
      [vim.diagnostic.severity.WARN] = '警',
      [vim.diagnostic.severity.INFO] = '情',
      [vim.diagnostic.severity.HINT] = '示',
    },
  },

  -- Can switch between these as you prefer
  virtual_text = true, -- Text shows up at the end of the line
  virtual_lines = false, -- Text shows up underneath the line, with virtual lines

  -- Auto open the float, so you can easily read the errors when jumping with `[d` and `]d`
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float {
        bufnr = bufnr,
        scope = 'cursor',
        focus = false,
      }
    end,
  },
}

vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- Step through the quickfix list (wraps around at either end)
vim.keymap.set('n', '<leader>j', function()
  if not pcall(vim.cmd.cnext) then pcall(vim.cmd.cfirst) end
end, { desc = 'Next quickfix item' })
vim.keymap.set('n', '<leader>k', function()
  if not pcall(vim.cmd.cprev) then pcall(vim.cmd.clast) end
end, { desc = 'Previous quickfix item' })

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Yank to the system clipboard (the regular `y` keeps using Neovim's own registers)
--  e.g. `<leader>yiw` yanks a word, `<leader>yy` yanks a line, or select text and press `<leader>y`
vim.keymap.set({ 'n', 'v' }, '<leader>y', '"+y', { desc = '[Y]ank to system clipboard' })
vim.keymap.set('n', '<leader>Y', '"+y$', { desc = '[Y]ank to end of line to system clipboard' })

-- Copy the current file's path to the system clipboard (works in oil buffers too)
local function copy_path(modifier)
  return function()
    local path = vim.api.nvim_buf_get_name(0):gsub('^oil://', '')
    if path == '' then return vim.notify('Buffer has no file path', vim.log.levels.WARN) end
    path = vim.fn.fnamemodify(path, modifier)
    vim.fn.setreg('+', path)
    vim.notify('Copied: ' .. path)
  end
end

vim.keymap.set('n', '<leader>cp', copy_path ':.', { desc = '[C]opy relative [P]ath' })
vim.keymap.set('n', '<leader>cP', copy_path ':p', { desc = '[C]opy absolute [P]ath' })

-- Needs `allow_remote_control yes` in kitty.conf
vim.keymap.set('n', '<leader>ot', function()
  if not vim.env.KITTY_WINDOW_ID then return vim.notify('Not running inside kitty', vim.log.levels.WARN) end
  -- Child processes have no /dev/tty, so talk to kitty over its socket (`listen_on` in kitty.conf)
  if not vim.env.KITTY_LISTEN_ON then return vim.notify('KITTY_LISTEN_ON not set: add `listen_on` to kitty.conf and restart kitty', vim.log.levels.WARN) end
  -- Open in the current file's directory (or the directory oil is showing); fall back to cwd
  local name = vim.api.nvim_buf_get_name(0):gsub('^oil://', '')
  local cwd = name == '' and vim.fn.getcwd() or vim.fn.fnamemodify(name, ':p:h')
  vim.system({ 'kitty', '@', '--to', vim.env.KITTY_LISTEN_ON, 'launch', '--type=window', '--cwd', cwd }, {}, function(out)
    if out.code ~= 0 then vim.schedule(function() vim.notify('kitty launch failed: ' .. out.stderr, vim.log.levels.ERROR) end) end
  end)
end, { desc = '[O]pen kitty [T]erminal' })

-- TIP: Disable arrow keys in normal mode
vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

-- Keybinds to make split navigation easier.
--  Use CTRL+<hjkl> to switch between windows
--
--  See `:help wincmd` for a list of all window commands
--  At the edge of nvim's own splits, focus moves on to the neighbouring kitty split.
local function set_kitty_var(value)
  if vim.env.KITTY_WINDOW_ID then
    io.stdout:write(string.format('\027]1337;SetUserVar=IS_NVIM=%s\007', vim.base64.encode(value)))
  end
end
vim.api.nvim_create_autocmd({ 'VimEnter', 'VimResume' }, { callback = function() set_kitty_var 'true' end })
vim.api.nvim_create_autocmd({ 'VimLeavePre', 'VimSuspend' }, { callback = function() set_kitty_var '' end })

local function navigate(key, kitty_dir)
  return function()
    local win = vim.api.nvim_get_current_win()
    vim.cmd('wincmd ' .. key)
    if win == vim.api.nvim_get_current_win() and vim.env.KITTY_LISTEN_ON then
      vim.system { 'kitten', '@', 'focus-window', '--match', 'neighbor:' .. kitty_dir }
    end
  end
end
vim.keymap.set('n', '<C-h>', navigate('h', 'left'), { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', navigate('l', 'right'), { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', navigate('j', 'bottom'), { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', navigate('k', 'top'), { desc = 'Move focus to the upper window' })

-- NOTE: Some terminals have colliding keymaps or are not able to send distinct keycodes
-- vim.keymap.set("n", "<C-S-h>", "<C-w>H", { desc = "Move window to the left" })
-- vim.keymap.set("n", "<C-S-l>", "<C-w>L", { desc = "Move window to the right" })
-- vim.keymap.set("n", "<C-S-j>", "<C-w>J", { desc = "Move window to the lower" })
-- vim.keymap.set("n", "<C-S-k>", "<C-w>K", { desc = "Move window to the upper" })

-- Undo tree (built-in since Neovim 0.12). See `:help undotree`
--  packadd runs on use: lazy.nvim resets the runtimepath at startup, which drops it
vim.keymap.set('n', '<leader>u', function()
  vim.cmd.packadd 'nvim.undotree'
  require('undotree').open()
end, { desc = 'Toggle [U]ndotree' })

-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.hl.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function() vim.hl.on_yank() end,
})


