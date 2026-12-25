require('plugins')
require('util')

-- =============================================================================
-- Telescope
-- ==============================================================================

local telescope = require('telescope')

local extensions = { 'file_browser', 'fzf' }

for _, extension in ipairs(extensions) do
  telescope.load_extension(extension)
end

local dropdown = {
  layout_strategy = 'vertical',
  layout_config = {
    height = 0.95,
    width = 0.95,
    preview_height = 0.7,
    prompt_position = 'top',
    mirror = false,
  },
}

local dropdown_no_preview = {
  previewer = false,
  layout_strategy = 'vertical',
  layout_config = {
    height = 0.9,
    width = 0.9,
    prompt_position = 'bottom',
  },
}

telescope.setup({
  defaults = {
    prompt_prefix = '> ',
  },
  pickers = {
    buffers = dropdown,
    file_browser = dropdown,
    find_files = dropdown_no_preview,
    git_files = dropdown,
    live_grep = dropdown,
    lsp_references = dropdown,
  },
  extensions = {
    fzf = {
      fuzzy = true,
      override_generic_sorter = true,
      override_file_sorter = true,
      case_mode = 'smart_case',
    },
  },
})

-- ==============================================================================
-- Treesitter
-- ==============================================================================

require('nvim-treesitter.configs').setup({
  ensure_installed = {
    'bash',
    'c',
    'cpp',
    'css',
    'glsl',
    'go',
    'html',
    'java',
    'javascript',
    'json',
    'latex',
    'lua',
    'nix',
    'python',
    'rust',
    'toml',
    'tsx',
    'typescript',
    'svelte',
  },

  highlight = {
    enable = true,
  },

  indent = {
    enable = true,
  },

  incremental_selection = {
    enable = true,
    keymaps = {
      init_selection = '<cr>',
      node_incremental = '<cr>',
      scope_incremental = '<tab>',
      node_decremental = '<bs>',
    },
  },

  additional_vim_regex_highlighting = false,
})

-- Setup  treesitter for just
require('tree-sitter-just').setup({})


-- ==============================================================================
-- LSP
-- ==============================================================================
require("mason").setup()
require("mason-lspconfig").setup()
require('lsp-progress').setup()

-- LSP keymaps (set up via LspAttach autocommand)
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client then
      client.server_capabilities.semanticTokensProvider = nil -- disable semantic highlighting
    end

    local bufnr = args.buf
    local opts = { buf = bufnr, noremap = true, silent = true }

    vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, opts)
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
    vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, opts)
    vim.keymap.set('n', 'gr', '<CMD>Telescope lsp_references<cr>', opts)
    vim.keymap.set('n', 'gy', vim.lsp.buf.type_definition, opts)
    vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
    vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, opts)
    vim.keymap.set('n', '<LEADER>rn', vim.lsp.buf.rename, opts)
    vim.keymap.set('n', '<SPACE>aa', vim.lsp.buf.code_action, opts)
    vim.keymap.set('n', '<LEADER>=', function() vim.lsp.buf.format({ async = true }) end, opts)
    vim.keymap.set('n', '<SPACE>tt', toggle_completion, opts)
  end,
})

local capabilities = require('cmp_nvim_lsp').default_capabilities()

local servers = {
  'clangd',
  'gopls',
  'lua_ls',
  'html',
  'htmx',
  'cssls',
  'pyright',
  'rust_analyzer',
  'ts_ls',
}

-- Configure LSP servers using vim.lsp.config (Neovim 0.11+)
for _, server in ipairs(servers) do
  local server_config = { capabilities = capabilities }
  if server == 'rust_analyzer' then
    server_config.settings = {
      ['rust-analyzer'] = {
        diagnostics = {
          disabled = { 'inactive-code' },
        },
      },
    }
  end
  vim.lsp.config[server] = server_config
end

-- Enable all configured servers
vim.lsp.enable(servers)

-- ==============================================================================
-- Luasnip
-- ==============================================================================
local luasnip = require('luasnip')

require('luasnip.loaders.from_snipmate').lazy_load()

luasnip.config.set_config({
  history = true,
  updateevents = 'TextChanged,TextChangedI',
})

-- ==============================================================================
-- LSP Autocomplete (nvim-cmp)
-- ==============================================================================
vim.opt.completeopt = { 'menu', 'menuone', 'noselect' }

local cmp = require('cmp')

cmp.setup({
  sources = {
    { name = 'buffer' },
    { name = 'luasnip' },
    { name = 'nvim_lsp' },
  },
  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert({
    ['<C-b>'] = cmp.mapping.scroll_docs(-4),
    ['<C-f>'] = cmp.mapping.scroll_docs(4),
    ['<C-Space>'] = cmp.mapping.complete(),
    ['<C-e>'] = cmp.mapping.abort(),
    ['<C-k>'] = cmp.mapping({
      i = function()
        if cmp.visible() then
          cmp.abort()
          toggle_completion()
        else
          cmp.complete()
          toggle_completion()
        end
      end,
    }),
    ['<CR>'] = cmp.mapping({
      i = function(fallback)
        if cmp.visible() then
          cmp.confirm({ behavior = cmp.ConfirmBehavior.Replace, select = false })
          toggle_completion()
        else
          fallback()
        end
      end,
    }),
  }),
})

cmp.setup.filetype('gitcommit', {
  sources = cmp.config.sources({
    { name = 'cmp_git' }, -- You can specify the `cmp_git` source if you were installed it.
  }, {
    { name = 'buffer' },
  }),
})

cmp.setup.cmdline({ '/', '?' }, {
  mapping = cmp.mapping.preset.cmdline(),
  sources = {
    { name = 'buffer' },
  },
})

-- ==============================================================================
-- Bufferline & Lualina
-- ==============================================================================

require('barbar').setup({
  animation = false,
  auto_hide = false,
  tabpages = true,
  closable = true,
  clickable = true,
  hide = { extensions = false, inactive = false },
  highlight_alternate = false,
  highlight_visible = false,
  icons = {
    buffer_index = true,
    filetype = { enabled = false },
    button = 'x',
    diagnostics = { enabled = true },
  },
  insert_at_end = true,
}
)

require('lualine').setup({
  options = {
    icons_enabled = true,
    lower = true,
    -- theme = 'base16',
    theme = 'gruvbox-material',
  },
  sections = {
    lualine_a = { 'mode' },
    lualine_b = { 'branch', { 'filename', file_status = true, path = 1 }, 'diff' },
    lualine_c = { require('lsp-progress').progress },
  },
})


-- =============================================================================
-- Startify
-- =============================================================================

vim.g.startify_custom_header = {
  '                                                            ',
  '                                                            ',
  '                                                            ',
  '                                        ░░                  ',
  '      ███████   █████   ██████  ██    ██ ██ ██████████      ',
  '     ░░██░░░██ ██░░░██ ██░░░░██░██   ░██░██░░██░░██░░██     ',
  '      ░██  ░██░███████░██   ░██░░██ ░██ ░██ ░██ ░██ ░██     ',
  '      ░██  ░██░██░░░░ ░██   ░██ ░░████  ░██ ░██ ░██ ░██     ',
  '      ███  ░██░░██████░░██████   ░░██   ░██ ███ ░██ ░██     ',
  '     ░░░   ░░  ░░░░░░  ░░░░░░     ░░    ░░ ░░░  ░░  ░░      ',
  '                                                            ',
  '                                                            ',
}

vim.g.startify_bookmarks = {
  { v = '~/dotfiles/etc/nvim/init.lua' },
}

vim.g.startify_commands = {
  { ch = { 'Health Check', ':checkhealth' } },
  { ps = { 'Plugin sync', ':LazySync' } },
  { pu = { 'Update neovim plugins', ':LazyUpdate' } },
  { ma = { 'LSP Language Servers', ':Mason' } },
  { h = { 'Help', ':help' } },
}

-- =============================================================================
-- Markdown
-- =============================================================================

vim.g.markdown_composer_autostart = 0
vim.g.markdown_composer_syntax_theme = 'dark'
vim.g.markdown_folding = 0
vim.g.vim_markdown_auto_insert_bullets = 0
vim.g.vim_markdown_conceal = 0
vim.g.vim_markdown_conceal_code_blocks = 0
vim.g.vim_markdown_new_list_item_indent = 0


-- =============================================================================
-- Miscellaneous
-- =============================================================================

vim.g.netrw_banner = 0
vim.g.netrw_liststyle = 3
vim.g.netrw_browse_split = 0
vim.g.netrw_altv = 1
vim.g.netrw_winsize = 20
map('n', '<F3>', '<CMD>Lexplore<CR>')

require('nvim_comment').setup()
vim.keymap.set('n', '<C-c>', '<CMD>CommentToggle<CR>', { silent = true })

-- vim.g.UltiSnipsExpandTrigger = '<tab>'
-- vim.g.UltiSnipsJumpBackwardTrigger = '<c-z>'
-- vim.g.UltiSnipsJumpForwardTrigger = '<c-b>'

vim.diagnostic.config({
  virtual_text = false,
  signs = true,
  underline = true,
})
