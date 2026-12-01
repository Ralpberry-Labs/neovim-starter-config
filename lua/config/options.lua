-- Editor options. See `:help option-list` or `:help 'optionname'` for any line.
local opt = vim.opt

-- Line numbers
opt.number = true          -- show the current line number
opt.relativenumber = true  -- relative numbers make `5j` / `12k` jumps easy

-- Mouse and clipboard
opt.mouse = 'a'
-- Sync with the system clipboard after startup (it can be slow to detect).
vim.schedule(function()
  opt.clipboard = 'unnamedplus'
end)

-- Indentation (per-language overrides belong in after/ftplugin/<ft>.lua)
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = 2
opt.smartindent = true
opt.breakindent = true     -- wrapped lines keep their indent

-- Search
opt.ignorecase = true      -- case-insensitive...
opt.smartcase = true       -- ...unless the pattern has a capital letter
opt.inccommand = 'split'   -- live preview of :s substitutions

-- UI
opt.signcolumn = 'yes'     -- always show, so text does not jump when signs appear
opt.cursorline = true
opt.scrolloff = 8          -- keep 8 lines visible above/below the cursor
opt.sidescrolloff = 8
opt.wrap = false
opt.termguicolors = true
opt.showmode = false       -- the statusline already shows the mode
opt.splitright = true
opt.splitbelow = true
opt.list = true
opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
opt.winborder = 'rounded'  -- default border for floating windows (hover, diagnostics)

-- Files and undo
opt.undofile = true        -- persistent undo across sessions
opt.swapfile = false
opt.confirm = true         -- ask instead of failing on :q with unsaved changes

-- Timing
opt.updatetime = 250       -- faster CursorHold (used for diagnostics/highlights)
opt.timeoutlen = 400       -- time to wait for a mapped sequence

-- Completion menu behaviour (blink.cmp draws its own menu, this is the fallback)
opt.completeopt = { 'menuone', 'noselect', 'popup' }

-- Folding: start with everything open; treesitter folds are set per buffer.
opt.foldlevel = 99
opt.foldlevelstart = 99
