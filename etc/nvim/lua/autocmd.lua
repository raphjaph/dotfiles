require('functions')

augroup({
  vimrc = {
    {
      'VimEnter,BufNewFile,BufFilePre,BufRead',
      '*.md',
      'set filetype=markdown',
    },
    {
      'VimEnter,BufNewFile,BufFilePre,BufRead',
      '*.tex',
      'set filetype=tex',
    },
    {
      'FileType',
      'markdown',
      'map<leader>m :ComposerStart<CR>',
    },
    {
      'VimEnter,BufEnter',
      '*.md,*.tex',
      'lua setup_markdown()',
    },
    {
      'FileType',
      'python',
      'setlocal shiftwidth=2 softtabstop=2 expandtab',
    },
    {
      'TextYankPost',
      '*',
      'lua vim.hl.hl_op({ higroup = "IncSearch", timeout = 1000 })',
    },
  },
})
