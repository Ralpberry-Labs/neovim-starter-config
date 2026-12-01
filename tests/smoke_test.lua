-- Headless smoke test for the core config (no network, no plugins).
-- Run from the repo root:  ./tests/run.sh
-- It loads init.lua with NVIM_STARTER_SKIP_PLUGINS=1 and checks the basics.

local failures = 0
local function check(name, cond)
  if cond then
    print('ok   ' .. name)
  else
    failures = failures + 1
    print('FAIL ' .. name)
  end
end

check('leader is space', vim.g.mapleader == ' ')
check('line numbers on', vim.o.number == true)
check('relative numbers on', vim.o.relativenumber == true)
check('persistent undo on', vim.o.undofile == true)
check('smartcase on', vim.o.ignorecase and vim.o.smartcase)
check('expandtab with width 2', vim.o.expandtab and vim.o.shiftwidth == 2)

local function has_map(mode, lhs)
  return vim.fn.maparg(lhs, mode) ~= ''
end
check('<leader>w mapped', has_map('n', ' w'))
check('<leader>e mapped', has_map('n', ' e'))
check('<C-h> mapped', has_map('n', '<C-H>'))
check('visual J mapped', has_map('v', 'J'))

local yank = vim.api.nvim_get_autocmds({ group = 'starter', event = 'TextYankPost' })
check('yank highlight autocmd', #yank == 1)

local attach = vim.api.nvim_get_autocmds({ group = 'starter-lsp-attach', event = 'LspAttach' })
check('LspAttach autocmd', #attach == 1)

check('lua_ls config resolves', vim.lsp.config.lua_ls ~= nil
  and vim.lsp.config.lua_ls.settings.Lua.runtime.version == 'LuaJIT')

-- Treesitter: Lua parser ships with Neovim, so a Lua buffer should get it.
vim.cmd('edit ' .. vim.fn.fnameescape(vim.fn.getcwd() .. '/init.lua'))
check('treesitter active for lua', vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()] ~= nil)

if failures > 0 then
  print(failures .. ' check(s) failed')
  vim.cmd('cquit 1')
else
  print('all checks passed')
  vim.cmd('qall!')
end
