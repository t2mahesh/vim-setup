#!/bin/bash

# Install dependencies
echo "Installing dependencies..."
sudo dnf install -y git curl vim tmux

# Install Vim-Plug
echo "Installing Vim-Plug..."
curl -fLo ~/.vim/autoload/plug.vim --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim

# Create .vim directory if it doesn't exist
echo "Creating .vim directory..."
mkdir -p ~/.vim/plugged

# Write .vimrc file
echo "Writing .vimrc file..."
cat > ~/.vimrc << EOF
"*****************************************************************************
" Vim-Plug core
"*****************************************************************************
let vimplug_exists = expand('~/.vim/autoload/plug.vim')
let curl_exists = executable('curl') ? 'curl' : ''

if !filereadable(vimplug_exists)
  if empty(curl_exists)
    echoerr "You have to install curl or first install vim-plug yourself!"
    execute "q!"
  endif
  echo "Installing Vim-Plug..."
  silent exec "!".curl_exists." -fLo ".shellescape(vimplug_exists)." --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim"
  autocmd VimEnter * PlugInstall
endif

"*****************************************************************************
" Plug install packages
"*****************************************************************************
call plug#begin(expand('~/.vim/plugged'))
Plug 'preservim/nerdtree'
Plug 'tpope/vim-commentary'
Plug 'habamax/vim-gruvbit'
call plug#end()

"*****************************************************************************
" Basic settings
"*****************************************************************************
set encoding=utf-8
set fileencoding=utf-8
set fileencodings=utf-8
set ttyfast
set nowrap
set ruler
set clipboard=unnamed
set mouse=a
set backspace=2
set belloff=all

if exists('$TMUX')
  set ttymouse=xterm2
endif

"*****************************************************************************
" Tabs and indentation
"*****************************************************************************
set tabstop=4
set softtabstop=0
set shiftwidth=4
set expandtab

"*****************************************************************************
" Searching
"*****************************************************************************
set hlsearch
set incsearch
set ignorecase
set smartcase

"*****************************************************************************
" Line numbers
"*****************************************************************************
set number relativenumber
autocmd InsertEnter * set relativenumber!
autocmd InsertLeave * set relativenumber

"*****************************************************************************
" Mappings
"*****************************************************************************
let mapleader = ','

" Split
noremap <Leader>h :<C-u>split<CR>
noremap <Leader>v :<C-u>vsplit<CR>

" Tabs
nnoremap <Tab> gt
nnoremap <S-Tab> gT
nnoremap <silent> <S-t> :tabnew<CR>
noremap <leader>te :tabe <C-R>=expand("%:p:h") . "/"<CR>

" Navigate back and forth or delete the buffer.
noremap <leader>z :bp<CR>
noremap <leader>x :bn<CR>
noremap <leader>c :bd<CR>

" Clean search (highlight)
nnoremap <silent> <leader><space> :noh<cr>

" Switching windows
noremap <C-j> <C-w>j
noremap <C-k> <C-w>k
noremap <C-l> <C-w>l
noremap <C-h> <C-w>h

" Vmap for maintain Visual Mode after shifting > and <
vmap < <gv
vmap > >gv

" Move visual block
vnoremap J :m '>+1<CR>gv=gv
vnoremap K :m '<-2<CR>gv=gv

"*****************************************************************************
" NERDTree config
"*****************************************************************************
nnoremap <F3> :NERDTreeToggle<CR>
autocmd BufWinEnter * silent NERDTreeMirror
let g:NERDTreeDirArrowExpandable = '▸'
let g:NERDTreeDirArrowCollapsible = '▾'

"*****************************************************************************
" Colorscheme
"****************************************************************************==

set termguicolors
colorscheme gruvbit
hi Normal guibg=NONE ctermbg=NONE

"*****************************************************************************
" Status line
"*****************************************************************************
set laststatus=2
set statusline=
set statusline+=%1*
set statusline+=\ %{ActiveGitBranch()}
set statusline+=\ 
set statusline+=%2*
set statusline+=\ %y
set statusline+=\ 
set statusline+=%5*
set statusline+=\ %f
set statusline+=\ %r
set statusline+=\ %m
set statusline+=%=
set statusline+=%4*
set statusline+=%{strlen(&fenc)?&fenc:'none'}
set statusline+=\ 
set statusline+=%{&ff}
set statusline+=\ 
set statusline+=%l
set statusline+=:
set statusline+=%L
set statusline+=\ %c
set statusline+=\ %P
set statusline+=\ 
hi User1 ctermbg=white ctermfg=black guibg=white guifg=black
hi User2 ctermbg=darkcyan ctermfg=black guibg=darkcyan guifg=black
hi User5 ctermbg=black ctermfg=darkcyan guibg=black guifg=darkcyan
hi User4 ctermbg=black ctermfg=grey guibg=black guifg=grey

function ActiveGitBranch()
  let b:gitbranch = get(b:, 'gitbranch', "#")
  return b:gitbranch
endfunction

function! StatuslineGitBranch()
  let b:gitbranch=""
  if &modifiable
    try
      let l:dir=expand('%:p:h')
      let l:gitrevparse = system("git -C ".l:dir." rev-parse --abbrev-ref HEAD")
      if !v:shell_error
        let b:gitbranch="".substitute(l:gitrevparse, '\n', '', 'g').""
      endif
    catch
    endtry
  endif
endfunction

augroup GetGitBranch
  autocmd!
  autocmd VimEnter,WinEnter,BufEnter * call StatuslineGitBranch()
augroup END

"*****************************************************************************
" Cursor line and column decoration
"*****************************************************************************
set cursorline
set cursorcolumn
highlight CursorColumn term=bold cterm=bold gui=bold
highlight CursorLine term=bold cterm=bold gui=bold

" Change the cursor between normal, replace and insert mode.
let &t_SI = "\e[5 q"
let &t_SR = "\e[4 q"
let &t_EI = "\e[1 q"

"*****************************************************************************
" Other settings
"*****************************************************************************
" Refresh/redraw the window.
noremap <F5> :redraw!<CR>

" Reopen the last edited position in files
if has("autocmd")
  au BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g'\"" | endif
endif
EOF

# Open Vim to install plugins
echo "Opening Vim to install plugins..."
vim +PlugInstall +qall
