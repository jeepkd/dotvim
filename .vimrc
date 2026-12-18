call plug#begin('~/.vim/plugged')

Plug 'Chiel92/vim-autoformat'
Plug 'airblade/vim-gitgutter'
Plug 'andrewradev/splitjoin.vim'
Plug 'christoomey/vim-tmux-navigator'
Plug 'flazz/vim-colorschemes'
Plug 'google/yapf', { 'rtp': 'plugins/vim', 'for': 'python' }
Plug 'jiangmiao/auto-pairs'
Plug 'junegunn/fzf', { 'dir': '~/.fzf', 'do': './install --all' }
Plug 'junegunn/fzf.vim'
Plug 'majutsushi/tagbar'
Plug 'mileszs/ack.vim'
Plug 'scrooloose/nerdcommenter'
Plug 'scrooloose/nerdtree'
Plug 'terryma/vim-multiple-cursors'
Plug 'thinca/vim-quickrun'
Plug 'tomasiser/vim-code-dark'
Plug 'tpope/vim-fugitive'
Plug 'tpope/vim-surround'
Plug 'vim-airline/vim-airline'
Plug 'vim-airline/vim-airline-themes'
Plug 'vim-syntastic/syntastic', { 'do': 'pip install flake8' }
Plug 'lifepillar/vim-mucomplete'

call plug#end()

set mouse=a
set nu
set expandtab           " enter spaces when tab is pressed
set textwidth=120       " break lines when line length increases
set tabstop=2           " use 4 spaces to represent tab
set shiftwidth=2        " number of spaces to use for auto indent
set autoindent          " copy indent from current line when starting a new line
set colorcolumn=80
set cursorline
set splitbelow
set splitright
set nowrap
set hls
set fillchars+=vert:│

" runtime path for fzf
set rtp+=~/.fzf

" Ack : Use ag instead of ack
if executable('ag')
  let g:ackprg = 'ag --vimgrep'
endif

" Colors: follow the terminal's light/dark background.
"   dark  -> codedark, light -> PaperColor (light variant)
" Startup guess: $COLORFGBG, else macOS appearance. Then Vim asks the terminal
" for its real background color (t_RB) and switches if the guess was wrong.
" On FocusGained it asks again, so flipping the terminal theme is picked up
" when you come back to Vim (in tmux this needs `set -g focus-events on`).
function! s:ApplyBackground(bg) abort
  if a:bg ==# 'light'
    if get(g:, 'colors_name', '') !=# 'PaperColor' | colorscheme PaperColor | endif
    if &background !=# 'light' | set background=light | endif
  else
    if get(g:, 'colors_name', '') !=# 'codedark' | colorscheme codedark | endif
  endif
endfunction

" Parse an OSC 11 reply like "\e]11;rgb:ffff/ffff/ffff\e\\" -> 'light'/'dark'/''.
function! s:BgFromOsc(resp) abort
  let m = matchlist(a:resp, '11;rgba\?:\(\x\+\)/\(\x\+\)/\(\x\+\)')
  if empty(m) | return '' | endif
  let [r, g, b] = map(m[1:3], 'str2nr(v:val[0:1], 16)')
  return (r * 299 + g * 587 + b * 114) / 1000 > 128 ? 'light' : 'dark'
endfunction

function! s:InitialBackground() abort
  if !empty($COLORFGBG)
    let bg = str2nr(split($COLORFGBG, ';')[-1])
    return (bg == 7 || bg >= 9) ? 'light' : 'dark'
  endif
  if has('mac') && executable('defaults')
    silent let style = system('defaults read -g AppleInterfaceStyle 2>/dev/null')
    return style =~? 'dark' ? 'dark' : 'light'
  endif
  return &background
endfunction

function! s:OnTermResponse() abort
  let bg = s:BgFromOsc(get(v:, 'termrbgresp', '') . get(v:, 'termosc', ''))
  if !empty(bg) | call s:ApplyBackground(bg) | endif
endfunction

augroup AutoBackground
  autocmd!
  autocmd TermResponseAll background,osc call s:OnTermResponse()
  autocmd FocusGained * if !empty(&t_RB) | call echoraw(&t_RB) | endif
augroup END

call s:ApplyBackground(s:InitialBackground())

" syntastic
set statusline+=%#warningmsg#
set statusline+=%{SyntasticStatuslineFlag()}
set statusline+=%*

" syntastic
let g:syntastic_always_populate_loc_list = 1
let g:syntastic_auto_loc_list = 0
let g:syntastic_check_on_open = 0
let g:syntastic_check_on_wq = 0
let g:syntastic_python_checkers = ['flake8']

" NERDCommenter
let g:NERDDefaultAlign = 'left'

" vim-airline
let g:airline#extensions#tabline#enabled = 1
let g:airline_powerline_fonts = 1

" MU autocomplete
set completeopt+=menuone
set completeopt+=noselect
let g:mucomplete#enable_auto_at_startup = 1

" Keymapping
map <C-k><C-b> :NERDTreeToggle<CR>

" Custom commands
command! Reload execute "so ~/.vimrc"
command! Vimrc execute "tabe ~/.vimrc"
