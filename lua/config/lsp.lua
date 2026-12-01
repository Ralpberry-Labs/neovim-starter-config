-- Language servers with Neovim's native LSP client (vim.lsp.config / vim.lsp.enable).
--
-- How the pieces fit:
--   * nvim-lspconfig ships ready-made server configs (cmd, filetypes, root markers)
--     as lsp/<name>.lua files that Neovim discovers on the runtimepath.
--   * mason.nvim downloads server binaries into Neovim's data folder.
--   * mason-lspconfig calls vim.lsp.enable() for every server Mason installed.
--   * vim.lsp.config() below adds or overrides settings per server.
--
-- Built-in LSP keymaps (Neovim 0.11+), active whenever a server attaches:
--   K     hover docs            grn   rename            gra  code action
--   grr   references            gri   implementation    grt  type definition
--   gO    document symbols      <C-s> signature help (insert mode)
--   [d ]d previous/next diagnostic

-- Diagnostics look ---------------------------------------------------------------
vim.diagnostic.config({
  severity_sort = true,
  underline = { severity = vim.diagnostic.severity.ERROR },
  virtual_text = { source = 'if_many', spacing = 2 },
  float = { source = 'if_many' },
  signs = vim.g.have_nerd_font and {
    text = {
      [vim.diagnostic.severity.ERROR] = '󰅚 ',
      [vim.diagnostic.severity.WARN] = '󰀪 ',
      [vim.diagnostic.severity.INFO] = '󰋽 ',
      [vim.diagnostic.severity.HINT] = '󰌶 ',
    },
  } or {},
})

-- Settings shared by every server -------------------------------------------------
local ok_blink, blink = pcall(require, 'blink.cmp')
if ok_blink then
  -- Tell servers which completion features blink.cmp supports (snippets, etc.)
  vim.lsp.config('*', { capabilities = blink.get_lsp_capabilities() })
end

-- Per-server settings ----------------------------------------------------------------
vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      runtime = { version = 'LuaJIT' },
      -- Make the server aware of Neovim's runtime files (vim.* API completion)
      workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
      diagnostics = { globals = { 'vim' } },
      completion = { callSnippet = 'Replace' },
    },
  },
})

-- Example: stricter Python type checking (uncomment after installing basedpyright)
-- vim.lsp.config('basedpyright', {
--   settings = { basedpyright = { analysis = { typeCheckingMode = 'standard' } } },
-- })

-- Install and enable servers ---------------------------------------------------------
-- Names are nvim-lspconfig names: see `:help lspconfig-all` or run :Mason.
local ensure_installed = {
  'lua_ls',
  -- 'basedpyright',   -- Python
  -- 'ts_ls',          -- TypeScript / JavaScript
  -- 'gopls',          -- Go
  -- 'rust_analyzer',  -- Rust
  -- 'jsonls', 'yamlls', 'bashls',
}

local ok_mason = pcall(function()
  require('mason').setup()
  require('mason-lspconfig').setup({
    ensure_installed = ensure_installed,
    automatic_enable = true, -- vim.lsp.enable() every server installed via Mason
  })
end)

-- Servers you installed yourself (system package manager, rustup, go install...)
-- are not known to Mason. Enable them by name; uncomment what you use.
-- vim.lsp.enable({ 'gopls', 'rust_analyzer' })

if not ok_mason then
  -- Without Mason, still try lua_ls if it is on $PATH.
  if vim.fn.executable('lua-language-server') == 1 then
    vim.lsp.enable('lua_ls')
  end
end

-- Extra behaviour when a server attaches to a buffer --------------------------------
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('starter-lsp-attach', { clear = true }),
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if not client then
      return
    end
    local buf = args.buf
    local function bmap(lhs, rhs, desc)
      vim.keymap.set('n', lhs, rhs, { buffer = buf, desc = 'LSP: ' .. desc })
    end

    bmap('gd', vim.lsp.buf.definition, 'Go to definition')
    bmap('gD', vim.lsp.buf.declaration, 'Go to declaration')
    bmap('<leader>cr', vim.lsp.buf.rename, 'Rename symbol')
    bmap('<leader>ca', vim.lsp.buf.code_action, 'Code action')

    -- Toggle inlay hints (type annotations shown inline) if the server supports them
    if client:supports_method('textDocument/inlayHint') then
      bmap('<leader>uh', function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }), { bufnr = buf })
      end, 'Toggle inlay hints')
    end

    -- Highlight other uses of the symbol under the cursor after a short pause
    if client:supports_method('textDocument/documentHighlight') then
      local hl_group = vim.api.nvim_create_augroup('starter-lsp-highlight-' .. buf, { clear = true })
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        group = hl_group,
        buffer = buf,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        group = hl_group,
        buffer = buf,
        callback = vim.lsp.buf.clear_references,
      })
    end
  end,
})

vim.api.nvim_create_autocmd('LspDetach', {
  group = vim.api.nvim_create_augroup('starter-lsp-detach', { clear = true }),
  callback = function(args)
    pcall(vim.api.nvim_del_augroup_by_name, 'starter-lsp-highlight-' .. args.buf)
    vim.lsp.buf.clear_references()
  end,
})
