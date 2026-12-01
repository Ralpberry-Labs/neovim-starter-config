-- General keymaps that do not depend on plugins.
-- Plugin and LSP keymaps live next to the plugin setup in plugins.lua / lsp.lua.
local map = vim.keymap.set

-- Clear search highlight with <Esc>
map('n', '<Esc>', '<cmd>nohlsearch<CR>', { desc = 'Clear search highlight' })

-- Save / quit
map('n', '<leader>w', '<cmd>write<CR>', { desc = 'Write file' })
map('n', '<leader>Q', '<cmd>qall<CR>', { desc = 'Quit all' })

-- Move between windows with Ctrl + h/j/k/l
map('n', '<C-h>', '<C-w>h', { desc = 'Window left' })
map('n', '<C-j>', '<C-w>j', { desc = 'Window down' })
map('n', '<C-k>', '<C-w>k', { desc = 'Window up' })
map('n', '<C-l>', '<C-w>l', { desc = 'Window right' })

-- Resize windows with Ctrl + arrows
map('n', '<C-Up>', '<cmd>resize +2<CR>', { desc = 'Taller window' })
map('n', '<C-Down>', '<cmd>resize -2<CR>', { desc = 'Shorter window' })
map('n', '<C-Left>', '<cmd>vertical resize -2<CR>', { desc = 'Narrower window' })
map('n', '<C-Right>', '<cmd>vertical resize +2<CR>', { desc = 'Wider window' })

-- Buffers
map('n', '<S-h>', '<cmd>bprevious<CR>', { desc = 'Previous buffer' })
map('n', '<S-l>', '<cmd>bnext<CR>', { desc = 'Next buffer' })
map('n', '<leader>bd', '<cmd>bdelete<CR>', { desc = 'Delete buffer' })

-- Keep the selection when indenting in visual mode
map('v', '<', '<gv', { desc = 'Indent left' })
map('v', '>', '>gv', { desc = 'Indent right' })

-- Move selected lines up/down
map('v', 'J', ":m '>+1<CR>gv=gv", { desc = 'Move selection down', silent = true })
map('v', 'K', ":m '<-2<CR>gv=gv", { desc = 'Move selection up', silent = true })

-- Keep the cursor centered when jumping half pages or through search results
map('n', '<C-d>', '<C-d>zz', { desc = 'Half page down (centered)' })
map('n', '<C-u>', '<C-u>zz', { desc = 'Half page up (centered)' })
map('n', 'n', 'nzzzv', { desc = 'Next match (centered)' })
map('n', 'N', 'Nzzzv', { desc = 'Previous match (centered)' })

-- Paste over a selection without losing the yanked text
map('x', '<leader>p', '"_dP', { desc = 'Paste without yanking' })

-- Diagnostics ([d and ]d are built in since Neovim 0.10)
map('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Show line diagnostics' })
map('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Diagnostics to location list' })

-- Leave terminal mode with a double <Esc>
map('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Toggle a few options quickly
map('n', '<leader>uw', function()
  vim.wo.wrap = not vim.wo.wrap
end, { desc = 'Toggle line wrap' })
map('n', '<leader>ur', function()
  vim.wo.relativenumber = not vim.wo.relativenumber
end, { desc = 'Toggle relative numbers' })
