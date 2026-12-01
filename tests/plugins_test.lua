-- Integration check, run by tests/run_plugins.sh after plugins were installed.
local failures = 0
local function check(name, cond)
  print((cond and 'ok   ' or 'FAIL ') .. name)
  if not cond then failures = failures + 1 end
end

for _, mod in ipairs({ 'telescope', 'telescope.builtin', 'blink.cmp', 'conform', 'gitsigns',
  'which-key', 'mason', 'mason-lspconfig', 'nvim-treesitter', 'tokyonight' }) do
  check('require ' .. mod, pcall(require, mod))
end
check('colorscheme is tokyonight', (vim.g.colors_name or ''):match('^tokyonight') ~= nil)
check('<leader>ff mapped', vim.fn.maparg(' ff', 'n') ~= '')
check('<leader>cf mapped', vim.fn.maparg(' cf', 'n') ~= '')
check(':PackUpdate exists', vim.fn.exists(':PackUpdate') == 2)
check('lua_ls has lspconfig defaults', vim.lsp.config.lua_ls.cmd ~= nil)
check('lua_ls keeps our settings', vim.lsp.config.lua_ls.settings.Lua.runtime.version == 'LuaJIT')
local caps = vim.lsp.config['*'] and vim.lsp.config['*'].capabilities
check('blink capabilities applied', caps ~= nil and caps.textDocument ~= nil)

if failures > 0 then vim.cmd('cquit 1') else print('all plugin checks passed'); vim.cmd('qall!') end
