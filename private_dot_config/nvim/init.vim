if &compatible
  set nocompatible
endif

set shell=bash
set guifont=DejaVuSansMonoNerdFont\ 11

call plug#begin()

" git wrapper
Plug 'tpope/vim-fugitive'
" linter
Plug 'prettier/vim-prettier', { 'do': 'yarn install' }
Plug 'neoclide/coc.nvim', {'branch': 'release'}

" Color theme for vim
" Plug 'arcticicestudio/nord-vim'
Plug 'morhetz/gruvbox'
" show colors directly in file
Plug 'ap/vim-css-color'
" fuzzy finder
Plug 'junegunn/fzf'
Plug 'junegunn/fzf.vim'
" use the virtualenv instead of global/user
Plug 'jmcantrell/vim-virtualenv'
Plug 'tpope/vim-sensible'
Plug 'tpope/vim-vinegar'
Plug 'tpope/vim-surround'
Plug 'lervag/vimtex'
Plug 'jiangmiao/auto-pairs'
Plug 'godlygeek/tabular'

" Copilot
" Plug 'github/copilot.vim'
Plug 'milanglacier/minuet-ai.nvim'

" All of your Plugins must be added before the following line
call plug#end()            " required

" set colorscheme
colorscheme gruvbox

set autoindent
set nowrap
set backspace=indent,eol,start
set ruler
set relativenumber
set number
set numberwidth=5
set cursorline
set ignorecase
set incsearch
set updatetime=300
set hidden
set expandtab
set softtabstop=2
set shiftwidth=2

" End of line
set list
set listchars=eol:$,tab:>-,trail:~

syntax on

filetype plugin indent on    " required

" Move temporary files to a secure location to protect against CVE-2017-1000382
if exists('$XDG_CACHE_HOME')
  let &g:directory=$XDG_CACHE_HOME
else
  let &g:directory=$HOME . '/.cache'
endif
let &g:undodir=&g:directory . '/vim/undo//'
let &g:backupdir=&g:directory . '/vim/backup//'
let &g:directory.='/vim/swap//'

" Latex stuff
" Make zathura default view and latex default tex flavor
let g:tex_flavor='latex'
let g:vimtex_view_method = 'zathura'
let g:vimtex_compiler_method = 'tectonic'

let g:vimtex_compiler_tectonic = {
    \ 'options' : [
    \   '-Z="shell-escape"',
    \   '--keep-logs'
    \ ],
    \}

" let g:vimtex_compiler_latexmk = {
"     \ 'options' : [
"     \   '-pdf',
"     \   '-shell-escape',
"     \   '-verbose',
"     \   '-file-line-error',
"     \   '-synctex=1',
"     \   '-interaction=nonstopmode',
"     \ ],
"     \}

" Run current file using <F7>
nmap <F7> :w<cr>:!clear;"%:p"<cr>

" Make shift-insert work like in Xterm
if has('gui_running')
	map <S-Insert> <MiddleMouse>
	map! <S-Insert> <MiddleMouse>
endif

let g:webdevicons_enable_ctrlp = 1

" Bind fzf to Ctrl-P
nnoremap <silent> <C-p> :FZF -m<cr>

" Bind <Esc> to exit terminal
tnoremap <Esc> <C-\><C-n>

" Use Alt to navigate window in any mode
" tnoremap <A-h> <C-\><C-N><C-w>h
" tnoremap <A-j> <C-\><C-N><C-w>j
" tnoremap <A-k> <C-\><C-N><C-w>k
" tnoremap <A-l> <C-\><C-N><C-w>l
" inoremap <A-h> <C-\><C-N><C-w>h
" inoremap <A-j> <C-\><C-N><C-w>j
" inoremap <A-k> <C-\><C-N><C-w>k
" inoremap <A-l> <C-\><C-N><C-w>l
" nnoremap <A-h> <C-w>h
" nnoremap <A-j> <C-w>j
" nnoremap <A-k> <C-w>k
" nnoremap <A-l> <C-w>l

" Prettier settings
let g:prettier#config#tab_width = '2'
let g:prettier#config#use_tabs = 'false'
command! -nargs=0 Prettier :CocCommand prettier.formatFile

"Coc settings and keymappings
inoremap <silent><expr> <TAB>
      \ pumvisible() ? "\<C-n>" :
      \ CheckBackSpace() ? "\<TAB>" :
      \ coc#refresh()
inoremap <expr><S-TAB> pumvisible() ? "\<C-p>" : "\<C-h>"

function! CheckBackSpace() abort
  let col = col('.') - 1
  return !col || getline('.')[col - 1]  =~# '\s'
endfunction

"Coc show documentation Shift+K
function! s:show_documentation()
  if CocAction('hasProvider', 'hover')
    call CocActionAsync('doHover')
  else
    execute '!' . &keywordprg . ' ' . expand('<cword>')
  endif
endfunction

nnoremap <silent> K :call <SID>show_documentation()<CR>

" GoTo code navigation
nnoremap <silent> gd <Plug>(coc-definition)
nnoremap <silent> gi <Plug>(coc-implementation)
nnoremap <silent> gr <Plug>(coc-references)


"
set statusline=%f%m%r%h%w\ 
set statusline+=[%{&ff}]
set statusline+=%=
set statusline+=[\%03.3b/\%02.2B]\ [POS=%04v]

set laststatus=2

call coc#add_extension(
  \ 'coc-json',
  \ 'coc-prettier',
  \ 'coc-html',
  \ 'coc-yaml',
  \ 'coc-css',
  \ 'coc-tsserver',
  \ 'coc-eslint',
  \ 'coc-python',
  \ 'coc-markdownlint',
  \ 'coc-marketplace',
  \ 'coc-emmet',
  \ 'coc-lists',
  \ 'coc-snippets',
  \ 'coc-go'
  \)

hi Normal ctermbg=NONE guibg=NONE

" Remap copilot to autocomplete using <C-j>
" let g:copilot_no_tab_map = v:true
" imap <silent><expr> <C-j> copilot#Accept("\<CR>")
"

lua << EOF
local function get_secure_openrouter_key()
    -- Memory cache check to avoid repetitive fork overhead on quick keystrokes
    if vim.g.minuet_openrouter_key and vim.g.minuet_openrouter_key ~= "" then
        return vim.g.minuet_openrouter_key
    end

    -- Pick the command mapping your local OS vault
    -- Linux (libsecret / secret-tool):
    local cmd = "secret-tool lookup service openrouter account " .. vim.fn.getenv("USER")
    
    -- macOS Keychain alternative (uncomment if you are running on a Mac):
    -- local cmd = "security find-generic-password -a $USER -s 'OPENROUTER_API_KEY' -w"

    local handle = io.popen(cmd)
    if not handle then return "" end

    local result = handle:read("*a")
    handle:close()

    -- Trim whitespace/newlines trailing from system outputs
    local clean_key = string.gsub(result, "%s+", "")
    if clean_key and clean_key ~= "" then
        vim.g.minuet_openrouter_key = clean_key -- Cache to runtime memory
        return clean_key
    end

    vim.notify("Minuet: Couldn't pull OpenRouter token from secure storage.", vim.log.levels.ERROR)
    return ""
end

require('minuet').setup {
  provider = 'openai_compatible',
  notify = "debug",
  request_timeout = 2.5,
  throttle = 1500, -- Increase to reduce costs and avoid rate limits
  debounce = 600, -- Increase to reduce costs and avoid rate limits
  provider_options = {
    openai_compatible = {
      name = "OpenRouter-deepseek",
      end_point = 'https://openrouter.ai/api/v1/chat/completions',
      model = "deepseek/deepseek-v4-flash",
      --  model = "mistralai/codestral-2508",
      api_key = get_secure_openrouter_key,
      optional = {
        max_tokens = 128,
        top_p = 0.9,
        provider = {
          sort = 'throughput',
          },
        reasoning = { effort = 'none' },
        },
      },
    },
  virtualtext = {
    auto_trigger_ft = { '*' },
    keymap = {
      accept = '<A-A>',
      accept_line = '<A-a>',
      accept_n_lines = '<A-z>',
      prev = '<A-N>',
      next = '<A-n>',
      dismiss = '<A-e>',
      },
    },
  duet = {
    provider = 'openai_compatible',
    preview = {
      cursor = '@',
      },
    provider_options = {
      openai_compatible = {
        name = "OpenRouter-deepseek",
        end_point = 'https://openrouter.ai/api/v1/chat/completions',
        -- model = "openrouter/auto",
        model = "deepseek/deepseek-v4-flash",
        api_key = get_secure_openrouter_key,
        stream = true,
        optional = {
          top_p = 0.9,
          reasoning = { effort = 'none' },
          provider = {
            sort = 'throughput',
            },
          },
        },
      },
    },
}
EOF

let g:AutoPairsShortcutJump = ''
let g:AutoPairsShortcutToggle = ''

nnoremap <silent> <A-p> :Minuet duet predict<CR>
nnoremap <silent> <A-a> :Minuet duet apply<CR>
nnoremap <silent> <A-d> :Minuet duet dismiss<CR>


