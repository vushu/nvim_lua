-- Disable compatibility to old-time vi
vim.opt.compatible = false
vim.opt.guicursor = "" -- removing the annoying q symbol


-- Settings
vim.opt.history = 700

-- Splits
vim.opt.splitright = true  -- Make vertical splits appear to the right
vim.opt.splitbelow = true  -- Make horizontal splits appear to the bottom

-- Search
vim.opt.hlsearch = true     -- Highlight searched pattern
vim.opt.ignorecase = true   -- Ignore case when pattern searching
vim.opt.incsearch = true    -- Refine search as each character is typed

-- Backspace
vim.opt.backspace = '2'  -- Make backspace delete past where insert mode began

-- Tab completion
vim.opt.wildmode = 'longest,list,full'
vim.opt.wildmenu = true

vim.opt.colorcolumn = '80'
vim.opt.completeopt = 'menu'

-- Show matching brackets
vim.opt.showmatch = true

-- Tab settings
vim.opt.smarttab = true     -- Tab to implied indentation depth automatically
vim.opt.wrap = false        -- Don't wrap text
vim.opt.encoding = 'utf8'
vim.opt.autoindent = true
vim.opt.smartindent = true

-- Files and backup
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.writebackup = false
vim.opt.fileformats = 'unix,dos,mac'
vim.opt.autoread = true

-- Syntax and filetype
vim.cmd('syntax on')
vim.cmd('filetype plugin indent on')

-- Line numbers
vim.opt.number = true
vim.opt.relativenumber = true

-- Leader key
vim.g.mapleader = ' '

-- Key mappings
-- Command mode with kj
vim.keymap.set('i', 'kj', '<Esc>', { noremap = true })

-- Fast saving
vim.keymap.set('n', '<leader>w', ':w!<CR>', { noremap = true })
vim.keymap.set('n', '<leader>q', ':q<CR>', { noremap = true })
vim.keymap.set('n', '<leader>n', ':Dirvish<CR>', { noremap = true })

-- Reload file
vim.g.f5msg = 'Buffer reloaded.'
vim.keymap.set('n', '<F5>', ':e<CR>:echo g:f5msg<CR>', { noremap = true })

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    'git',
    'clone',
    '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    '--branch=stable',
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Plugin setup
require('lazy').setup({
  -- Editing enhancements
  { 'luochen1990/rainbow' },
  { 'tpope/vim-surround' },
  { 'bronson/vim-trailing-whitespace' },
  { 'Chiel92/vim-autoformat' },
  { 'machakann/vim-highlightedyank' },
  { 'lfilho/cosco.vim' },
  { 'tpope/vim-unimpaired' },
  { 'Raimondi/delimitMate' },
  { 'scrooloose/nerdcommenter' },
  
  -- Buffer management
  { 'ap/vim-buftabline' },
  
  -- Fuzzy finder
  { 'junegunn/fzf', build = './install --bin' },
  { 'junegunn/fzf.vim' },
  { 'pbogut/fzf-mru.vim' },
  
  -- File explorer
  { 'justinmk/vim-dirvish' },
  { 'kristijanhusak/vim-dirvish-git' },
  
  -- Navigation
  { 'christoomey/vim-tmux-navigator' },
  
  -- Language support
  { 'sheerun/vim-polyglot' },
  
  -- LSP and autocompletion
  {
    'neovim/nvim-lspconfig',
    config = function()
      -- D language server (serve-d) - only if available in PATH
      if vim.fn.executable('serve-d') == 1 then
        vim.lsp.config('serve_d', {
          cmd = { 'serve-d' },
          filetypes = { 'd' },
          root_markers = { 'dub.json', 'dub.sdl', '.git' },
        })
        
        vim.api.nvim_create_autocmd('FileType', {
          pattern = 'd',
          callback = function()
            vim.lsp.enable('serve_d')
          end,
        })
      end
      
      -- C/C++ language server (clangd) - only if available in PATH
      if vim.fn.executable('clangd') == 1 then
        vim.lsp.config('clangd', {
          cmd = { 'clangd' },
          filetypes = { 'c', 'cpp', 'objc', 'objcpp' },
          root_markers = { 'compile_commands.json', '.git' },
        })
        
        vim.api.nvim_create_autocmd('FileType', {
          pattern = { 'c', 'cpp', 'objc', 'objcpp' },
          callback = function()
            vim.lsp.enable('clangd')
          end,
        })
      end
      
      -- LSP keybindings
      vim.api.nvim_create_autocmd('LspAttach', {
        callback = function(args)
          local opts = { buffer = args.buf }
          vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
          vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, opts)
          vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)
          vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, opts)
          vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
          vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
          vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, opts)
        end,
      })
    end
  },
  {
    'hrsh7th/nvim-cmp',
    dependencies = {
      'hrsh7th/cmp-nvim-lsp',
      'hrsh7th/cmp-buffer',
      'hrsh7th/cmp-path',
      'L3MON4D3/LuaSnip',
      'saadparwaiz1/cmp_luasnip',
    },
    config = function()
      local cmp = require('cmp')
      local luasnip = require('luasnip')
      
      cmp.setup({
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
          ['<CR>'] = cmp.mapping.confirm({ select = true }),
          ['<Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            elseif luasnip.expand_or_jumpable() then
              luasnip.expand_or_jump()
            else
              fallback()
            end
          end, { 'i', 's' }),
          ['<S-Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            elseif luasnip.jumpable(-1) then
              luasnip.jump(-1)
            else
              fallback()
            end
          end, { 'i', 's' }),
        }),
        sources = cmp.config.sources({
          { name = 'nvim_lsp' },
          { name = 'luasnip' },
        }, {
          { name = 'buffer' },
          { name = 'path' },
        }),
      })
    end
  },
  
  -- Theme
  { 'morhetz/gruvbox' },
  { 'itchyny/lightline.vim' },
  { 'shinchu/lightline-gruvbox.vim' },
})

-- Editor settings
vim.opt.hidden = true
vim.opt.cmdheight = 2
vim.opt.updatetime = 300
vim.opt.shortmess:append('c')
vim.opt.signcolumn = 'yes'

-- Custom mappings
vim.keymap.set('n', '<leader><CR>', ':nohl<CR>', { noremap = true })

-- Autoformat
vim.api.nvim_create_autocmd('FileType', {
  pattern = '*',
  callback = function()
    vim.keymap.set('n', '<leader>f', ':Autoformat<CR>', { buffer = true, noremap = true })
  end,
})

-- Exit terminal with ESC
vim.keymap.set('t', '<Esc>', '<C-\\><C-n>', { noremap = true })

-- Navigate Buffers
vim.keymap.set('n', '<leader>T', ':enew<CR>', { noremap = true })
vim.keymap.set('n', '<leader>l', ':bnext<CR>', { noremap = true })
vim.keymap.set('n', '<leader>h', ':bprevious<CR>', { noremap = true })
vim.keymap.set('n', '<leader>bq', ':bp <BAR> bd #<CR>', { noremap = true })

-- Fast keys autocommands
local filetypes = 'dart,glsl,fsharp,cpp,c,haxe,java,typescript,javascript,css,rust,cs,d'

vim.api.nvim_create_augroup('fast_keys', { clear = true })

vim.api.nvim_create_autocmd('FileType', {
  group = 'fast_keys',
  pattern = vim.split(filetypes, ','),
  callback = function()
    local opts = { buffer = true, noremap = true, silent = true }
    vim.keymap.set('n', '<leader>;', '<Plug>(cosco-commaOrSemiColon)', { buffer = true, silent = true })
    vim.keymap.set('i', '<C-a>', '<ESC><Plug>(cosco-commaOrSemiColon)', { buffer = true, silent = true })
    vim.keymap.set('i', '<C-o>', '<ESC>A();', opts)
    vim.keymap.set('i', '<C-c>', '<ESC>ci)<CR>', opts)
    vim.keymap.set('i', '<C-j>', '<ESC>j', opts)
    vim.keymap.set('i', '<C-k>', '<ESC>k', opts)
    vim.keymap.set('i', '<C-l>', '<ESC>A', opts)
    vim.keymap.set('i', '<C-h>', '<ESC>I', opts)
    vim.keymap.set('i', '<C-f>', '<ESC>A() {<CR>}<ESC>O', opts)
    vim.keymap.set('i', '<C-b>', '<ESC>A {<CR>}<ESC>O', opts)
    vim.keymap.set('i', '<C-v>', '<ESC>"0p', opts)
    vim.keymap.set('i', '<C-s>', '<ESC>S', opts)
    vim.keymap.set('n', '<leader>0', 'f)ci)', opts)
    vim.keymap.set('n', '<leader>9', 'F(ci)', opts)
    vim.keymap.set('n', '<leader>\'', 'f"ci"', opts)
    vim.keymap.set('n', '<leader>"', 'F"ci"', opts)
  end,
})

vim.api.nvim_create_autocmd('FileType', {
  group = 'fast_keys',
  pattern = 'ruby',
  callback = function()
    vim.keymap.set('i', '<C-b>', '<ESC>A do<CR>end<ESC>O', { buffer = true, noremap = true, silent = true })
  end,
})

vim.api.nvim_create_autocmd('FileType', {
  group = 'fast_keys',
  pattern = 'html',
  callback = function()
    vim.keymap.set('n', '<leader>.', 'f<F>ldt<i', { buffer = true, noremap = true })
  end,
})

-- Project drawer
vim.api.nvim_create_augroup('ProjectDrawer', { clear = true })
vim.api.nvim_create_autocmd('VimEnter', {
  group = 'ProjectDrawer',
  callback = function()
    if vim.fn.argc() == 0 then
      vim.cmd('Dirvish')
    end
  end,
})

-- Resize window
vim.keymap.set('', '<A-y>', '<C-w>>', { silent = true })
vim.keymap.set('', '<A-i>', '<C-W>-', { silent = true })
vim.keymap.set('', '<A-u>', '<C-W>+', { silent = true })
vim.keymap.set('', '<A-o>', '<C-w><', { silent = true })

-- Split buffer
vim.keymap.set('n', '<C-s>', ':vsplit<CR>', { noremap = true })
vim.keymap.set('n', '<C-d>', ':split<CR>', { noremap = true })

-- Navigate windows
vim.keymap.set('', '<C-J>', '<C-W>j<C-W>_', {})
vim.keymap.set('', '<C-K>', '<C-W>k<C-W>_', {})

-- Note: Neovim handles bracketed paste mode automatically, no manual setup needed

vim.keymap.set('n', '<leader>t', ':registers<CR>', { noremap = true })

-- Copy to clipboard
vim.keymap.set('v', '<leader>y', '"+y', { noremap = true })
vim.keymap.set('n', '<leader>Y', '"+yg_', { noremap = true })
vim.keymap.set('n', '<leader>y', '"+y', { noremap = true })

-- Paste from clipboard
vim.keymap.set('n', '<leader>p', '"+p', { noremap = true })
vim.keymap.set('n', '<leader>P', '"+P', { noremap = true })
vim.keymap.set('v', '<leader>p', '"+p', { noremap = true })
vim.keymap.set('v', '<leader>P', '"+P', { noremap = true })

-- FZF settings
vim.cmd([[
function! s:find_git_root()
    return system('git rev-parse --show-toplevel 2> /dev/null')[:-2]
endfunction

command! ProjectFiles execute 'Files' s:find_git_root()
]])

-- FZF mappings
vim.keymap.set('n', '<leader><tab>', '<plug>(fzf-maps-n)', { noremap = true })
vim.keymap.set('x', '<leader><tab>', '<plug>(fzf-maps-x)', { noremap = true })
vim.keymap.set('o', '<leader><tab>', '<plug>(fzf-maps-o)', { noremap = true })

-- Insert mode completion
vim.keymap.set('i', '<c-x><c-k>', '<plug>(fzf-complete-word)', {})
vim.keymap.set('i', '<c-x><c-f>', '<plug>(fzf-complete-path)', {})
vim.keymap.set('i', '<c-x><c-j>', '<plug>(fzf-complete-file-ag)', {})
vim.keymap.set('i', '<c-x><c-l>', '<plug>(fzf-complete-line)', {})

vim.keymap.set('n', '<leader>r', ':FZFMru<CR>', { noremap = true })
vim.keymap.set('n', '<leader>e', ':ProjectFiles<CR>', { noremap = true })

-- Evaluate (open init config)
vim.api.nvim_create_autocmd('FileType', {
  pattern = '*',
  callback = function()
    vim.keymap.set('n', '<leader>v', ':vsplit ~/.config/nvim/init.lua<CR>', { buffer = true, noremap = true })
  end,
})

-- Theme
vim.opt.cursorline = true    -- Highlight current line
vim.opt.cursorcolumn = true  -- Highlight current column
vim.g.rainbow_active = 1

-- Buftabline
vim.keymap.set('n', '<leader><BS><BS>', ':bufdo bd<CR>', { noremap = true })
vim.keymap.set('n', '<leader>1', '<Plug>BufTabLine.Go(1)', { noremap = true })
vim.keymap.set('n', '<leader>2', '<Plug>BufTabLine.Go(2)', { noremap = true })
vim.keymap.set('n', '<leader>3', '<Plug>BufTabLine.Go(3)', { noremap = true })
vim.keymap.set('n', '<leader>4', '<Plug>BufTabLine.Go(4)', { noremap = true })
vim.keymap.set('n', '<leader>5', '<Plug>BufTabLine.Go(5)', { noremap = true })
vim.keymap.set('n', '<leader>6', '<Plug>BufTabLine.Go(6)', { noremap = true })
vim.keymap.set('n', '<leader>7', '<Plug>BufTabLine.Go(7)', { noremap = true })
vim.keymap.set('n', '<leader>8', '<Plug>BufTabLine.Go(8)', { noremap = true })
vim.keymap.set('n', '<leader>9', '<Plug>BufTabLine.Go(9)', { noremap = true })
vim.keymap.set('n', '<leader>0', '<Plug>BufTabLine.Go(0)', { noremap = true })

vim.g.buftabline_show = 2      -- Always show
vim.g.buftabline_numbers = 2   -- Ordinal from left-to-right

-- Toggle theme function
vim.cmd([[
function! ToggleTheme()
    let &background = ( &background == "dark"? "light" : "dark" )
    if exists("g:lightline")
      runtime autoload/lightline/colorscheme/gruvbox.vim
      call lightline#colorscheme()
    endif
endfunction
]])

vim.opt.background = 'dark'
vim.keymap.set('n', '<leader>bg', ':call ToggleTheme()<CR>', { noremap = true })

-- Gruvbox theme
vim.cmd('colorscheme gruvbox')
vim.g.gruvbox_contrast_dark = 'hard'
vim.g.lightline = { colorscheme = 'gruvbox' }
