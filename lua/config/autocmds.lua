-- Autocommands: small behaviours that run on editor events.
local group = vim.api.nvim_create_augroup('starter', { clear = true })
local autocmd = vim.api.nvim_create_autocmd

-- Briefly highlight yanked text
autocmd('TextYankPost', {
  group = group,
  desc = 'Highlight on yank',
  callback = function()
    vim.hl.on_yank({ timeout = 200 })
  end,
})

-- Reopen files at the last cursor position
autocmd('BufReadPost', {
  group = group,
  desc = 'Restore cursor position',
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    local lines = vim.api.nvim_buf_line_count(args.buf)
    local ft = vim.bo[args.buf].filetype
    if mark[1] > 0 and mark[1] <= lines and ft ~= 'gitcommit' then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Keep splits equal when the terminal is resized
autocmd('VimResized', {
  group = group,
  desc = 'Equalize splits on resize',
  command = 'tabdo wincmd =',
})

-- Close helper windows with q
autocmd('FileType', {
  group = group,
  pattern = { 'help', 'qf', 'checkhealth', 'man', 'lspinfo' },
  desc = 'Close with q',
  callback = function(args)
    vim.bo[args.buf].buflisted = false
    vim.keymap.set('n', 'q', '<cmd>close<CR>', { buffer = args.buf, silent = true })
  end,
})

-- Wrap and spell-check prose
autocmd('FileType', {
  group = group,
  pattern = { 'markdown', 'text', 'gitcommit' },
  desc = 'Wrap and spell for prose',
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})

-- Treesitter highlighting, folds and indent for any filetype with a parser.
-- Neovim ships parsers for c, lua, vim, vimdoc, query, markdown and
-- markdown_inline; nvim-treesitter installs more (see plugins.lua).
autocmd('FileType', {
  group = group,
  desc = 'Start treesitter when a parser exists',
  callback = function(args)
    if not pcall(vim.treesitter.start, args.buf) then
      return -- no parser for this filetype: keep regex syntax highlighting
    end
    vim.wo[0][0].foldmethod = 'expr'
    vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    if package.loaded['nvim-treesitter'] then
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
