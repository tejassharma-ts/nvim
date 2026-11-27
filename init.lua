-- Entry point. Everything lives in `lua/`:
--   lua/config/options.lua   core options, leader keys
--   lua/config/keymaps.lua   keymaps, diagnostics, basic autocommands
--   lua/config/autocmds.lua  terminal background sync
--   lua/config/lazy.lua      lazy.nvim bootstrap + setup
--   lua/plugins/*.lua        one plugin spec per file (auto-imported)

-- NOTE: options must load first so <leader> is set before plugins are loaded
require 'config.options'
require 'config.keymaps'
require 'config.autocmds'
require 'config.lazy'

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
