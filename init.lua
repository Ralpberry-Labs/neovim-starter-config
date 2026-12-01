-- neovim-starter-config: a small, documented Neovim config in Lua.
-- Requires Neovim 0.12 or newer (it uses the built-in plugin manager vim.pack).
--
-- Load order matters:
--   1. leader keys (must be set before any mapping that uses <leader>)
--   2. options, keymaps, autocommands (no plugins needed)
--   3. plugins (installed and configured with vim.pack)
--   4. LSP (uses mason + blink.cmp from step 3 when available)

if vim.fn.has('nvim-0.12') == 0 then
  vim.api.nvim_echo({
    { 'neovim-starter-config needs Neovim 0.12 or newer (it uses vim.pack).\n', 'ErrorMsg' },
    { 'Your version: ' .. tostring(vim.version()), 'WarningMsg' },
  }, true, {})
  return
end

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Set to false if your terminal font is not a Nerd Font.
vim.g.have_nerd_font = true

require('config.options')
require('config.keymaps')
require('config.autocmds')
require('config.plugins')
require('config.lsp')
