-- Plugins, installed and updated by the built-in plugin manager `vim.pack`.
--   :PackUpdate      review and apply plugin updates (`:write` confirms, `:quit` cancels)
--   :PackClean       delete plugins that are no longer listed below
-- Plugin revisions are pinned in nvim-pack-lock.json (commit it with your config).
-- See `:help vim.pack` for details.

-- Escape hatch for tests and troubleshooting: NVIM_STARTER_SKIP_PLUGINS=1 nvim
if vim.env.NVIM_STARTER_SKIP_PLUGINS then
  return
end

local function gh(repo)
  return 'https://github.com/' .. repo
end

-- Hooks must be registered before vim.pack.add() so they also run on first install.
vim.api.nvim_create_autocmd('PackChanged', {
  group = vim.api.nvim_create_augroup('starter-pack-hooks', { clear = true }),
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == 'nvim-treesitter' and kind == 'update' then
      if not ev.data.active then
        vim.cmd.packadd('nvim-treesitter')
      end
      -- Parsers must match the plugin version after every update.
      pcall(function()
        require('nvim-treesitter').update()
      end)
    end
  end,
})

vim.pack.add({
  -- Look
  gh('folke/tokyonight.nvim'),

  -- Fuzzy finding (telescope + its utility library)
  gh('nvim-lua/plenary.nvim'),
  { src = gh('nvim-telescope/telescope.nvim'), version = vim.version.range('*') },

  -- LSP: server configs, installer, and the glue between them
  gh('neovim/nvim-lspconfig'),
  gh('mason-org/mason.nvim'),
  gh('mason-org/mason-lspconfig.nvim'),

  -- Completion (v1 release tags ship prebuilt fuzzy-matcher binaries)
  { src = gh('saghen/blink.cmp'), version = vim.version.range('1') },
  gh('rafamadriz/friendly-snippets'),

  -- Formatting, git signs, keymap hints
  gh('stevearc/conform.nvim'),
  gh('lewis6991/gitsigns.nvim'),
  gh('folke/which-key.nvim'),

  -- Treesitter parsers and queries (the `main` branch targets Neovim 0.12)
  { src = gh('nvim-treesitter/nvim-treesitter'), version = 'main' },
})

-- Small helper so one broken plugin does not stop the rest of the config.
local function setup(name, fn)
  local ok, err = pcall(fn)
  if not ok then
    vim.notify(('[starter] %s: %s'):format(name, err), vim.log.levels.WARN)
  end
end

local map = vim.keymap.set

-- Colorscheme -----------------------------------------------------------------
setup('tokyonight', function()
  require('tokyonight').setup({ style = 'night' })
  vim.cmd.colorscheme('tokyonight')
end)

-- Telescope: fuzzy find files, text, buffers, help, symbols ---------------------
setup('telescope', function()
  local telescope = require('telescope')
  telescope.setup({
    defaults = {
      path_display = { 'truncate' },
      file_ignore_patterns = { '%.git/', 'node_modules/' },
    },
    pickers = {
      find_files = { hidden = true }, -- include dotfiles (still respects .gitignore)
    },
  })

  local builtin = require('telescope.builtin')
  map('n', '<leader>ff', builtin.find_files, { desc = 'Find files' })
  map('n', '<leader>fg', builtin.live_grep, { desc = 'Grep in project (needs ripgrep)' })
  map('n', '<leader>fw', builtin.grep_string, { desc = 'Grep word under cursor' })
  map('n', '<leader>fb', builtin.buffers, { desc = 'Find buffers' })
  map('n', '<leader>fr', builtin.oldfiles, { desc = 'Recent files' })
  map('n', '<leader>fh', builtin.help_tags, { desc = 'Help tags' })
  map('n', '<leader>fk', builtin.keymaps, { desc = 'Keymaps' })
  map('n', '<leader>fd', builtin.diagnostics, { desc = 'Diagnostics' })
  map('n', '<leader>fs', builtin.lsp_document_symbols, { desc = 'Document symbols' })
  map('n', '<leader>fS', builtin.lsp_dynamic_workspace_symbols, { desc = 'Workspace symbols' })
  map('n', '<leader>f.', builtin.resume, { desc = 'Resume last search' })
  map('n', '<leader>/', builtin.current_buffer_fuzzy_find, { desc = 'Fuzzy search in buffer' })
  map('n', '<leader>fn', function()
    builtin.find_files({ cwd = vim.fn.stdpath('config') })
  end, { desc = 'Find Neovim config files' })
end)

-- Completion ------------------------------------------------------------------
setup('blink.cmp', function()
  require('blink.cmp').setup({
    -- 'default': <C-y> accept, <C-n>/<C-p> select, <C-space> open, <C-e> close
    -- Prefer Tab/Enter? use preset = 'super-tab' or 'enter'.
    keymap = { preset = 'default' },
    appearance = { nerd_font_variant = 'mono' },
    completion = {
      documentation = { auto_show = true, auto_show_delay_ms = 300 },
    },
    sources = { default = { 'lsp', 'path', 'snippets', 'buffer' } },
    signature = { enabled = true },
    fuzzy = { implementation = 'prefer_rust_with_warning' },
  })
end)

-- Formatting --------------------------------------------------------------------
setup('conform', function()
  local conform = require('conform')
  conform.setup({
    -- Formatters are external programs: install them with :Mason or your OS.
    formatters_by_ft = {
      lua = { 'stylua' },
      python = { 'ruff_format' },
      javascript = { 'prettierd', 'prettier', stop_after_first = true },
      typescript = { 'prettierd', 'prettier', stop_after_first = true },
      json = { 'prettierd', 'prettier', stop_after_first = true },
      go = { 'gofmt' },
      rust = { 'rustfmt' },
      sh = { 'shfmt' },
    },
    format_on_save = function(bufnr)
      if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
        return nil
      end
      return { timeout_ms = 1000, lsp_format = 'fallback' }
    end,
  })

  map({ 'n', 'v' }, '<leader>cf', function()
    conform.format({ async = true, lsp_format = 'fallback' })
  end, { desc = 'Format buffer/selection' })

  map('n', '<leader>uf', function()
    vim.g.disable_autoformat = not vim.g.disable_autoformat
    vim.notify('Format on save: ' .. (vim.g.disable_autoformat and 'off' or 'on'))
  end, { desc = 'Toggle format on save' })
end)

-- Git signs in the gutter ---------------------------------------------------------
setup('gitsigns', function()
  require('gitsigns').setup({
    on_attach = function(bufnr)
      local gs = require('gitsigns')
      local function bmap(lhs, rhs, desc)
        map('n', lhs, rhs, { buffer = bufnr, desc = desc })
      end
      bmap(']h', function() gs.nav_hunk('next') end, 'Next git hunk')
      bmap('[h', function() gs.nav_hunk('prev') end, 'Previous git hunk')
      bmap('<leader>hs', gs.stage_hunk, 'Stage hunk')
      bmap('<leader>hr', gs.reset_hunk, 'Reset hunk')
      bmap('<leader>hp', gs.preview_hunk, 'Preview hunk')
      bmap('<leader>hb', gs.blame_line, 'Blame line')
      bmap('<leader>hd', gs.diffthis, 'Diff against index')
    end,
  })
end)

-- which-key: shows pending keybindings in a popup -------------------------------
setup('which-key', function()
  require('which-key').setup({
    delay = 300,
    icons = { mappings = vim.g.have_nerd_font },
    spec = {
      { '<leader>b', group = 'buffer' },
      { '<leader>c', group = 'code' },
      { '<leader>f', group = 'find' },
      { '<leader>h', group = 'git hunk' },
      { '<leader>u', group = 'toggle' },
    },
  })
end)

-- Treesitter parsers ----------------------------------------------------------------
-- nvim-treesitter (main) compiles parsers locally, so it needs the `tree-sitter`
-- CLI and a C compiler. Without them we skip installs and use built-in parsers.
setup('nvim-treesitter', function()
  local ts = require('nvim-treesitter')
  ts.setup({})
  if vim.fn.executable('tree-sitter') == 1 then
    ts.install({
      'bash', 'css', 'diff', 'go', 'html', 'javascript', 'json', 'python',
      'regex', 'rust', 'toml', 'tsx', 'typescript', 'yaml',
    })
  end
end)

-- Plugin management commands ------------------------------------------------------
vim.api.nvim_create_user_command('PackUpdate', function()
  vim.pack.update()
end, { desc = 'Update plugins (review, then :write to apply)' })

vim.api.nvim_create_user_command('PackClean', function()
  local unused = vim.iter(vim.pack.get())
    :filter(function(p) return not p.active end)
    :map(function(p) return p.spec.name end)
    :totable()
  if #unused == 0 then
    vim.notify('No unused plugins')
    return
  end
  vim.pack.del(unused)
  vim.notify('Deleted: ' .. table.concat(unused, ', '))
end, { desc = 'Delete plugins no longer in the config' })
