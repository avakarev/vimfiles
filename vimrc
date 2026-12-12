set nocompatible          " Needed for 'vim -u vimrc -es', which doesn't reset it
set encoding=utf-8 nobomb " Must precede scriptencoding. BOM often causes trouble
scriptencoding utf-8      " Specify the character encoding used in the script

" Group for this file's autocommands. Cleared here so re-sourcing the vimrc
" doesn't add duplicates; use 'autocmd vimrc ...' below.
augroup vimrc
    autocmd!
augroup END

" English messages and menus. Must come before 'filetype' and 'syntax on',
" which load the menus; 'langmenu' has no effect after that
if has("unix")
    " Try to use english locale on every system. silent! avoids E197 on
    " machines where en_US.UTF-8 isn't generated (common on Debian/Ubuntu)
    silent! language en_US.UTF-8
    set langmenu=none " Use the untranslated (English) menus
endif


""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"                       minpac                             "
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

function! PackInit() abort
    packadd minpac

    " verbose 3 lists every plugin in the progress window, even when up to date
    call minpac#init({'verbose': 3})

    " minpac must have {'type': 'opt'} so that it can be loaded with `packadd`
    call minpac#add('k-takata/minpac', {'type': 'opt'})

    " Define plugins
    call minpac#add('andymass/vim-matchup')
    call minpac#add('avakarev/vim-watchdog')
    call minpac#add('ervandew/supertab')
    " call minpac#add('github/copilot.vim')
    call minpac#add('jlanzarotta/bufexplorer')
    call minpac#add('preservim/nerdtree')
    call minpac#add('tpope/vim-commentary')
    call minpac#add('tpope/vim-fugitive')
    call minpac#add('tpope/vim-surround')
    call minpac#add('vim-scripts/TaskList.vim')
    call minpac#add('vim-scripts/YankRing.vim')
    call minpac#add('dense-analysis/ale')
    call minpac#add('yegappan/mru')

    " Define syntax plugins
    call minpac#add('Glench/Vim-Jinja2-Syntax')
    call minpac#add('fatih/vim-go')
    call minpac#add('grafana/vim-alloy')
    call minpac#add('hashivim/vim-terraform')
    call minpac#add('leafOfTree/vim-vue-plugin')
    call minpac#add('mustache/vim-mustache-handlebars')
    call minpac#add('othree/html5.vim')
    call minpac#add('rust-lang/rust.vim')

    " Define colorschemes
    call minpac#add('https://codeberg.org/lifepillar/vim-solarized8.git', {'type': 'opt', 'name': 'solarized8'})
    call minpac#add('avakarev/xoria256.vim', {'type': 'opt'})
    call minpac#add('cocopon/iceberg.vim', {'type': 'opt'})
    call minpac#add('drewtempelmeyer/palenight.vim', {'type': 'opt'})
    call minpac#add('jnurmine/Zenburn', {'type': 'opt'})
    call minpac#add('jonathanfilip/vim-lucius', {'type': 'opt'})
    call minpac#add('joshdick/onedark.vim', {'type': 'opt'})
    call minpac#add('junegunn/seoul256.vim', {'type': 'opt'})
    call minpac#add('nanotech/jellybeans.vim', {'type': 'opt'})
    call minpac#add('nordtheme/vim', {'type': 'opt', 'name': 'nord'})
    call minpac#add('sainnhe/edge', {'type': 'opt'})
    call minpac#add('sainnhe/gruvbox-material', {'type': 'opt'})
    call minpac#add('sainnhe/sonokai', {'type': 'opt'})
endfunction

" Define minpac commands
command! PackUpdate call PackInit() | call minpac#update()
command! PackClean  call PackInit() | call minpac#clean()
command! PackStatus packadd minpac | call minpac#status()

filetype plugin indent on


""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"                  Syntax highlighting                     "
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

set background=dark " Text background should be dark
syntax on " Enable syntax highlighting

" 24-bit colors only when the terminal says it supports them via $COLORTERM.
" Otherwise colors break in terminals (and tmux setups) without truecolor
if has("termguicolors") && $COLORTERM =~# 'truecolor\|24bit'
    set termguicolors
endif

if has("gui_running") || &t_Co >= 256
    packadd xoria256.vim
    colorscheme xoria256+
endif
" With fewer colors keep Vim's built-in highlighting. Not 'colorscheme
" default': it runs 'set bg&', which undoes background=dark above


""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"                      Cursor                              "
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

set scrolloff=3     " Minimal number of screen lines to keep above and below the cursor
set sidescroll=1    " Minimal number of columns to scroll horizontally
set sidescrolloff=3 " Minimal number of screen columns to keep to the left and to the right of the cursor if 'nowrap' is set

" Ctrl+j moves cursor 5 lines down
noremap <C-j> 5j
" Ctrl+k moves cursor 5 lines up
noremap <C-k> 5k

" Move by screen line when lines wrap. Use real j/k with a count (5j) and in
" operator-pending mode, so dj/yj/cj stay linewise
nnoremap <expr> j v:count ? 'j' : 'gj'
nnoremap <expr> k v:count ? 'k' : 'gk'
xnoremap <expr> j v:count ? 'j' : 'gj'
xnoremap <expr> k v:count ? 'k' : 'gk'

" Highlight current line
if (&t_Co >= 256) || has("gui_running") || ($TERM_PROGRAM == "iTerm.app") || ($COLORTERM == "gnome-terminal")
    set cursorline
    autocmd vimrc WinLeave * setlocal nocursorline
    autocmd vimrc WinEnter * setlocal cursorline
endif

" Make cursor shape as line in insert mode and as block in other cases
if !has("gui_running")
    let &t_SI = "\e[6 q"  " bar cursor in insert mode
    let &t_SR = "\e[4 q"  " underline cursor in replace mode
    let &t_EI = "\e[2 q"  " block cursor otherwise
endif

" Jump to the last known cursor position (line and column), same checks as
" Vim's defaults.vim. Skipped for commit messages and rebase todo lists,
" which are new content under a reused file name, for xxd and tutor, and in
" diff mode, where the windows should stay aligned
function! RestoreCurPrevPos() abort
    let line = line("'\"")
    if line >= 1 && line <= line("$") && &filetype !~# 'commit'
                \ && index(['xxd', 'gitrebase', 'tutor'], &filetype) == -1
                \ && !&diff
        execute "normal! g`\""
    endif
endfunction

autocmd vimrc BufReadPost * call RestoreCurPrevPos()


""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"                    Editor behaviour                      "
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

set nomodeline  " Disable setting vim mode from documents

" Encodings to try when reading a file, in order. ucs-bom must come first to
" detect UTF-16/32 by BOM. cp1251 is the legacy Windows encoding for Ukrainian;
" as an 8-bit encoding it never fails, so it must be the last entry
set fileencodings=ucs-bom,utf-8,cp1251

" Re-read a file changed outside of Vim if it has no unsaved changes. Vim
" checks on regaining focus (GUI, and terminals with focus reporting; tmux
" needs 'focus-events on') and after :! commands, so no FocusGained checktime
" autocmd is needed. Changes made while Vim keeps focus are only picked up on
" the next check; use :checktime or :e to reload sooner
set autoread

set confirm " Y-N-C prompt if closing with unsaved changes.

" Don't jump to the start of line when moving around (scrolling)
set nostartofline " Affects: CTRL-D, CTRL-U, CTRL-B, CTRL-F, G, H, M, L, gg

set hidden         " When a buffer is brought to foreground, remember undo history and marks
set ttimeoutlen=50 " The time in ms that is waited for a key code to complete
set timeoutlen=600 " The time in ms to wait after typing the leader key

let mapleader = "," " Change the mapleader from \ to ,

" Map ,, to PageDown key and ,. to PageUp
noremap <leader>, <PageDown>
noremap <leader>. <PageUp>

" Making it so ; works like : for commands
nnoremap ; :

" Opens the file in a new tab
nnoremap gf <C-W>gf

set whichwrap+=h,l  " Make possible navigate between line in cursor on first/last position
set backspace=indent,eol,start " Allow backspacing over everything in insert mode
set nrformats-=octal " Prevent <C-a>/<C-x> from treating 0-prefixed numbers as octal

" :grep pattern populates the quickfix list
set grepprg=rg\ --vimgrep\ --smart-case
set grepformat=%f:%l:%c:%m

" Find word under cursor recursively in current directory
nnoremap <silent> <leader>ff :silent grep! -w -F -- <C-r>=shellescape(expand('<cword>'), 1)<CR><CR>:cwindow<CR>:redraw!<CR>

" Indent/unindent lines
nnoremap <silent> > >>
nnoremap <silent> < <<
xnoremap > >gv
xnoremap < <gv

" Go to beginning/end of the line
nnoremap <leader>h ^
nnoremap <leader>l $

" Don't use Ex mode, use Q for formatting
nnoremap Q gqap
xnoremap Q gq

" Easier navigation in insert mode
noremap! <C-a> <Home>
noremap! <C-e> <End>

" Easier navigation in command mode
cnoremap <C-h> <left>
cnoremap <C-l> <right>
cnoremap <C-b> <S-left>
cnoremap <C-f> <S-right>

" Make Ctrl+k delete to end of line, like in Bash
cnoremap <C-k> <C-\>estrpart(getcmdline(), 0, getcmdpos()-1)<CR>

" Yanking till end of the line (default Y is yy, D and C are already correct)
nnoremap Y y$

" Toggle variable and report the change:
"  wrap
nnoremap <leader>tw :set invwrap wrap?<CR>
"  list
nnoremap <leader>tl :set invlist list?<CR>
"  highlighting of search matches
nnoremap <leader>th :set invhls hls?<CR>
"  numbers
nnoremap <leader>tn :set number!<Bar> set number?<CR>
"  folding
nnoremap <leader>tf :call ToggleFolding()<CR>
function! ToggleFolding()
    set foldenable! foldenable?
    " A column with the specified width is shown at the side
    " of the window which indicates open and closed folds.
    if &foldenable
        set foldcolumn=3
    else
        set foldcolumn=0
    endif
endfunction
"  end-of-line @ end-of-file
nnoremap <leader>tb :call ToggleEOLatEOF()<CR>
function! ToggleEOLatEOF()
    " Toggle writing <EOL> after the last line, for all buffers. ON is Vim's
    " default; OFF writes files without a trailing newline.
    let g:eol_at_eof_enabled = !get(g:, 'eol_at_eof_enabled', 1)
    augroup EOLatEOF
        autocmd!
        if g:eol_at_eof_enabled
            autocmd BufWritePre * setlocal fixendofline
        else
            autocmd BufWritePre * setlocal nofixendofline noendofline
        endif
    augroup END
    echo "EOL at EOF turned " . (g:eol_at_eof_enabled ? "ON" : "OFF")
endfunction
"  spell
nnoremap <leader>ts :set spell! <Bar> set spell?<CR>
"  relative number
nnoremap <leader>tr :set relativenumber!<Bar> set relativenumber?<CR>
"  highlighting of overlength
nnoremap <leader>to :call ToggleOverLengthHi()<CR>
function! ToggleOverLengthHi() abort
    " Matches belong to the window, so the state is kept per window too.
    " matchadd() leaves :match free for other uses
    if exists('w:overlength_match')
        silent! call matchdelete(w:overlength_match)
        unlet w:overlength_match
        echo "overlength highlight off"
    else
        " Highlight string parts that go over the 80 column limit
        highlight OverLength ctermbg=darkgrey ctermfg=lightgrey guibg=#FFD9D9
        let w:overlength_match = matchadd('OverLength', '\%81v.\+')
        echo "overlength highlight on"
    endif
endfunction

" yy, dd and p works with system clipboard
set clipboard=unnamed,unnamedplus

set history=1000    " Remember more commands and search history

set nobackup nowritebackup noswapfile " Disable backups and swapfile

" For modern standards in :TOhtml output (CSS is already the default)
let html_use_xhtml      = 1
let html_ignore_folding = 1
let html_number_lines   = 0

" Formatoptions on top of the default 'tcq', in the order presented in fo-table
set formatoptions+=r " Continue the comment header automatically on <CR>
set formatoptions-=o " Don't insert comment leader with 'o' or 'O'
set formatoptions+=n " Recognize numbered lists when autoindenting
set formatoptions+=2 " Use second line of paragraph when autoindenting
set formatoptions+=l " Don't break long lines in insert mode
set formatoptions+=1 " Don't break lines after one-letter words, if possible

set switchbuf+=usetab,newtab " quickfix window results will be opened in separate tab


""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"                      Appearance                          "
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

set number      " Enable line numbers
set showmatch   " Show matching parentheses
set matchtime=3 " Duration to show matching brace (1/10 sec)

set nowrap      " Do not wrap lines
set linebreak   " Do not break words
set display+=lastline " Show as much of a long line as possible instead of @@@
if has("linebreak")
    " String to put at the beginning of lines that have been wrapped: ↪
    let &showbreak = nr2char(8618).' '
endif

set belloff=all " Silence all bell events

set lazyredraw " Screen will not be redrawn while executing macros

set winminheight=0 " Minimal height of a window, when it's not the current window
set report=0       " Show a report when something was changed. 0 means 'all'

set foldmethod=syntax " The kind of folding used for the current window
set foldlevelstart=99 " Useful to always start editing with no folds closed
set nofoldenable      " Start with folding off, <leader>tf turns it on

" Spelling: English always (ships with Vim), plus German and Ukrainian once
" `make spell` has built them. Without the file Vim would prompt to
" download it every time spell checking is turned on
set spelllang=en
for s:lang in ['de', 'uk']
    if filereadable(expand('~/.vim/spell/' . s:lang . '.utf-8.spl'))
        execute 'set spelllang+=' . s:lang
    endif
endfor
unlet s:lang

set spellsuggest=best,10
nnoremap <leader>ss z=
nnoremap <leader>sn ]s
nnoremap <leader>sp [s

set splitbelow splitright " New window goes below (:sp) and right (:vs)

" Fast window switching
nnoremap <leader>w <C-W>w
nnoremap <Tab> <C-W>w
xnoremap <Tab> <C-W>w

" Resize splits when the window is resized
autocmd vimrc VimResized * wincmd =

" Resize windows
noremap <C-Left> <C-W><<C-W><
noremap <C-Right> <C-W>><C-W>>
noremap <C-Up> <C-W>+<C-W>+
noremap <C-Down> <C-W>-<C-W>-

" Display extra whitespace, toggle it with list!
set list listchars=tab:»·,trail:·
" set listchars+=eol:¬,extends:>,precedes:<,nbsp:_

" Highlight invisible characters. 'nbsp', 'tab' and 'trail' use SpecialKey,
" which xoria256 already colors green. Give 'NonText' ('eol', 'extends' and
" 'precedes') the same green instead of xoria256's grey
highlight NonText ctermfg=77 guifg=#5fdf5f


""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"                 Statusline & titlestring                 "
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

set laststatus=2 " Always show status line
set showcmd      " Show key commands in status line
set ruler        " Show current position of cursor in status line

" Nice window title
if has('title')
    set title " Show the filename in the window titlebar

    " Restore title on exit to home path instead of default 'Thanks for flying Vim'
    let &titleold = substitute(getcwd(), $HOME, "~", '')

    " Redefine title string format
    set titlestring=
    set titlestring+=%(\ %{expand(\"%:p:~\")}%)%(\ %a%) " fullpath/name of current file
endif


""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"                   Search & Replace                       "
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

set hlsearch   " Highlight search matches
set incsearch  " Highlight search matches as you type them
set ignorecase " Case-insensitive searching
set smartcase  " If the search pattern contains upper case chars, override 'ignorecase' option
set gdefault   " By default add 'g' flag to search/replace. Add 'g' to toggle

" Don't move on *
nnoremap * *<C-o>

" Keep search matches in the middle of the window.
nnoremap n nzzzv
nnoremap N Nzzzv

" Turn off search matches highlighting and clear any message displayed
nnoremap <leader><Space> :nohlsearch<Bar>:echo<CR>
nnoremap <Space> <Cmd>nohlsearch<Bar>echo<CR>


""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"                       Completion                         "
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

" Completion options
set completeopt-=preview " annoying window on the top
set completeopt+=longest " do not select the first variant by default
set completeopt+=menuone " always show the completion menu

set pumheight=8 " Keep a small completion window

" Hitting TAB in command mode will show possible completions above command line
set wildmenu
if exists('+wildoptions') && (has('patch-8.2.4325') || has('nvim'))
  set wildoptions+=pum " Use popup menu for command-line completion
endif

" A file that matches with one of these patterns is ignored when completing file or directory names
set wildignore+=.hg,.git,.svn                  " Version control
set wildignore+=*.jpg,*.bmp,*.gif,*.png,*.jpeg " Binary images
set wildignore+=*.swp,*.bak,*.pyc,*.class      " Other


""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"                      Indentation                         "
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

set expandtab     " Turn tabs to spaces
set tabstop=4     " Number of spaces that a <Tab> in the file counts for
set shiftwidth=4  " Number of spaces to use for each step of (auto)indent
" <Tab>/<BS> while editing move by 'shiftwidth', so the two can't drift apart
" and 'smarttab' isn't needed. Set 'shiftwidth' alone to change both
set softtabstop=-1
set shiftround    " Use multiple of shiftwidth when indenting with '<' and '>'

set autoindent " Indent new line to the level of the previous one
set copyindent " Copy the previous indentation on autoindenting


""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"                       Tabline                            "
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

" Ctrl+l moves to the next tab
nnoremap <C-l> :tabnext<CR>
" Ctrl+h moves to the previous tab
nnoremap <C-h> :tabprevious<CR>
" Ctrl+n creates a new tab
nnoremap <C-n> :tabnew<CR>

function! MyTabLabel(n)
    let buflist = tabpagebuflist(a:n)
    let winnr = tabpagewinnr(a:n)
    let buflen = tabpagewinnr(a:n, '$')
    let bufname = fnamemodify(bufname(buflist[winnr - 1]), ':t')

    let label = '#' . a:n . ' '
    let label .= bufname == '' ? 'Empty' : bufname
    let label .= '(' . buflen . ')'

    return label
endfunction

function! MyTabLine()
    let s = ''
    let is_curr = 0

    for i in range(tabpagenr('$'))
        let is_curr = (i + 1 == tabpagenr()) ? 1 : 0
        let s .= is_curr ? '%#TabLineSel#' : '%#TabLine#'
        let s .= '%' . (i + 1) . 'T'
        let s .= is_curr ? ' ~>' : ''
        let s .= ' %{MyTabLabel(' . (i + 1) . ')} '
    endfor

    let s .= '%#TabLineFill#%T'
    if tabpagenr('$') > 1
        let s .= '%=%#TabLine#%999Xx'
    endif

    return s
endfunction

set tabline=%!MyTabLine()

" Map <leader>+num for switching to tab by number
noremap <leader>1 1gt
noremap <leader>2 2gt
noremap <leader>3 3gt
noremap <leader>4 4gt
noremap <leader>5 5gt
noremap <leader>6 6gt
noremap <leader>7 7gt
noremap <leader>8 8gt
noremap <leader>9 9gt


""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"                       Filetypes                          "
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

" Try to detect filetype by interpreter directive. Only a real shebang
" counts, so a comment like '# python settings' on line 1 is ignored
function! DetectLangByShebang()
    let shebang = getline(1)
    if shebang !~# '^#!'
        return
    endif
    if shebang =~# '\<\(ruby\|rake\)\>'
        setlocal filetype=ruby
    elseif shebang =~# '\<node\(js\)\=\>'
        setlocal filetype=javascript
    elseif shebang =~# '\<python[0-9.]*\>'
        setlocal filetype=python
    endif
endfunction

" Prefill new file with template, depends on filetype
function! LoadTemplate()
    let dir  = $HOME . '/.vim/tmpl/'
    let name = expand('%:t') " file name only, so paths like src/app.rb still match
    let ext  = expand('%:e')
    let tmpl = ''

    " Try first by exact file name - app.rb, Dockerfile
    if filereadable(dir . name)
        let tmpl = dir . name
    else
        " Then by mask: a dotted template that ends the name after a
        " separator - foo_test.go uses test.go. The longest mask wins.
        for path in glob(dir . '*.*', 0, 1)
            let mask = fnamemodify(path, ':t')
            if len(mask) > len(fnamemodify(tmpl, ':t'))
                        \ && name =~# '[._-]\V' . escape(mask, '\') . '\$'
                let tmpl = path
            endif
        endfor
    endif

    " And then just by extension - rb
    if empty(tmpl) && !empty(ext) && filereadable(dir . ext)
        let tmpl = dir . ext
    endif

    if empty(tmpl)
        return
    endif

    silent! execute '0read ' . fnameescape(tmpl)

    " Remove all empty lines at the end of file and set cursor to the first line
    silent! %s#\($\n\s*\)\+\%$## | execute ':1'
endfunction

" Set up custom filetype settings
augroup CustomFiletypes
    autocmd!
    " Detection for files Vim doesn't recognize. setfiletype only applies when
    " no filetype was detected, so e.g. bash/README.md stays markdown
    autocmd BufNewFile,BufRead *vimpagerrc* setfiletype vim
    autocmd BufNewFile,BufRead *bash_profile* setfiletype sh
    autocmd BufNewFile,BufRead *bash/* setfiletype sh
    " dotenv files are 'export KEY=value' lines, so use sh everywhere. Not
    " setfiletype: Vim 9.2+ detects them as 'env', which doesn't highlight
    " export, and 9.1 detects only .env (as sh)
    autocmd BufNewFile,BufRead .env,.env.* set filetype=sh
    autocmd BufNewFile,BufRead *zsh/* setfiletype zsh
    autocmd BufNewFile,BufRead *.tt2 setfiletype tt2
    autocmd BufNewFile,BufRead */nginx/* setfiletype nginx
    autocmd BufNewFile,BufRead .taskrc setfiletype conf
    autocmd BufNewFile,BufRead *.plist setfiletype xml
    autocmd BufNewFile,BufRead {Capfile,Kirkfile,Thorfile,*.god,*.cap,*.eye} setfiletype ruby
    autocmd BufNewFile,BufRead *.todo setfiletype text
    autocmd BufNewFile,BufRead .dotfilesrc setfiletype json
    autocmd BufNewFile,BufRead *.txt.gotmpl setfiletype text
    autocmd BufNewFile,BufRead *.yaml.gotmpl setfiletype yaml
    autocmd BufNewFile,BufRead *.html.gotmpl setfiletype gohtmltmpl

    " By filetype, not *.txt, so help files, CMakeLists.txt etc. keep their settings
    autocmd FileType text setlocal spell foldcolumn=0 tabstop=2 shiftwidth=2
    autocmd FileType markdown setlocal spell foldcolumn=0
    autocmd FileType scss,css,jade,html,html.handlebars,javascript,json,typescript,vue setlocal tabstop=2 shiftwidth=2
    autocmd FileType ruby,eruby,yaml,smarty,sshconfig setlocal tabstop=2 shiftwidth=2
    autocmd FileType sh,conf call DetectLangByShebang()
    autocmd FileType go setlocal nolist

    " Various pretyped templates when new file is created with Vim
    autocmd BufNewFile * call LoadTemplate()

augroup END

" Easy filetype switching
amenu SetSyntax.markdown :setlocal filetype=markdown<CR>
amenu SetSyntax.lua :setlocal filetype=lua<CR>
amenu SetSyntax.xml :setlocal filetype=xml<CR>
amenu SetSyntax.javascript :setlocal filetype=javascript<CR>
amenu SetSyntax.json :setlocal filetype=json<CR>
amenu SetSyntax.tt2 :setlocal filetype=tt2<CR>
amenu SetSyntax.vim :setlocal filetype=vim<CR>
amenu SetSyntax.sh :setlocal filetype=sh<CR>
amenu SetSyntax.html :setlocal filetype=html<CR>
amenu SetSyntax.css :setlocal filetype=css<CR>
amenu SetSyntax.python :setlocal filetype=python<CR>
amenu SetSyntax.ruby :setlocal filetype=ruby<CR>
nnoremap <leader>_ :emenu SetSyntax.

" Easy text formatting
amenu FormatText.json :%!python3 -m json.tool<CR>


""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"                         Utils                            "
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

" Write file with sudo when opened without it
command! W execute 'write !sudo tee ' . shellescape(expand('%'), 1) . ' >/dev/null' | if !v:shell_error | edit! | endif

" Quickly edit/reload the vimrc file
nnoremap <leader>ev :tabedit $MYVIMRC<CR>
" nnoremap <leader>ev <C-w><C-v><C-l>:edit $MYVIMRC<CR>
nnoremap <leader>sv :source $MYVIMRC<CR>

" Set working directory to that of the current file (:cwd or :cd.)
" Only expands when typed as the whole ':' command, not inside searches
cnoreabbrev <expr> cwd (getcmdtype() ==# ':' && getcmdline() ==# 'cwd') ? 'lcd %:p:h' : 'cwd'
cnoreabbrev <expr> cd. (getcmdtype() ==# ':' && getcmdline() ==# 'cd.') ? 'lcd %:p:h' : 'cd.'

" Pull word under cursor into the replace formula, as a whole word so that
" e.g. 'foo' doesn't also match 'food'
nnoremap <leader>rr :%s/\<<C-r>=expand("<cword>")<CR>\>/?/c

" Strip all trailing whitespace in the current file. 'e' skips E486 when there
" is none, keeppatterns leaves the last search pattern and history alone
nnoremap <leader>sw :keeppatterns %s/\s\+$//e<CR>

" Retab the document (convert tabs to spaces)
nnoremap <leader>rt :retab!<CR>

" Prints current file full path
" TODO: use -nargs=? and some optional param to show "%:s" or "%:p"
command! ShowPath :echo expand("%:p")
nnoremap <leader>fi :ShowPath<CR>

" Prints current file size
command! ShowSize :echo s:FileSize()
function! s:FileSize()
    let bytes = getfsize(expand("%:p"))
    if bytes <= 0
        return ""
    endif
    if bytes < 1024
        return bytes . " Bytes"
    else
        return (bytes / 1024) . " kB"
    endif
endfunction

" Date/time helpers
command! AppendNow  :execute "normal a".strftime("%c")
command! AppendDate :execute "normal a".strftime("%Y-%m-%d")
command! AppendTime :execute "normal a".strftime("%H:%M")
command! AppendDateTime :execute "normal a".strftime("%Y-%m-%d %H:%M")


""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"                        Plugins                           "
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""


"                     [ Fugitive ]

nnoremap <leader>gs :Git<CR>
nnoremap <leader>gd :Gdiffsplit<CR>
nnoremap <leader>gb :Git blame<CR>
set diffopt+=vertical


"                       [ MRU ]

nnoremap <leader>m :MRU<CR>
let MRU_File = $HOME.'/.vim/local/mru_recent_files'
let MRU_Max_Entries = 20
let MRU_Add_Menu = 0 " No File > Recent Files menu, use :MRU instead


"                      [ NERDTree ]

let NERDTreeQuitOnOpen = 1  " Closes the tree window after opening a file
let NERDTreeWinSize    = 45 " Sets the window size when the NERDTree is opened
let NERDTreeMinimalUI  = 1  " Disables the 'Bookmarks' label and 'Press ? for help' text
let NERDTreeIgnore     = ['\.hg','\.svn','\.DS_Store','\.pyc','\.class']
let NERDTreeShowHidden = 1  " Show hidden files in NERDTree by default
let NERDTreeChDirMode  = 1  " Change vim's current working directory
" Mouse clicks only reach Vim in the GUI: 'mouse' stays empty in the terminal
" on purpose, so the terminal's own text selection and copy keep working
let NERDTreeMouseMode  = 2  " Single click will open directory nodes, and double click will - file nodes
let NERDTreeBookmarksFile = $HOME . '/.vim/local/NERDTreeBookmarks' " This is where bookmarks are saved

" Toggle NERDTree side pane
nnoremap <C-e> :NERDTreeToggle<CR>
" Find current file in NERDTree
nnoremap <C-x> :NERDTreeFind<CR>

" Close the tab if NERDTree is the only window remaining in it.
" In the last tab this also exits Vim. Vim 9 doesn't allow :quit inside
" BufEnter (E1312), so feed it as keys to run after the autocmd; ':<BS>'
" clears the command line afterwards
autocmd vimrc BufEnter * if winnr('$') == 1 && exists('b:NERDTree') && b:NERDTree.isTabTree() | call feedkeys(":quit\<CR>:\<BS>") | endif


"                     [ Supertab ]

let g:SuperTabDefaultCompletionType = "context"
let g:SuperTabLongestHighlight = 1


"                     [ Tasklist ]

nmap <leader>tt <Plug>TaskList


"                     [ YankRing ]

nnoremap <leader>yr :YRShow<CR>
let g:yankring_history_dir = $HOME . '/.vim/local'
let g:yankring_max_history = 200
let g:yankring_max_display = 200
let g:yankring_window_use_separate = 1
let g:yankring_window_height = 13
let g:yankring_replace_n_pkey = ''
let g:yankring_replace_n_nkey = ''


"                     [ ALE ]
" Lint on enter, save and filetype change (ALE defaults), but not while typing
let g:ale_lint_on_text_changed = 'never'

nnoremap <leader>ta :ALEToggle<CR>

" Go: ALE's defaults minus gopls. vim-go already runs gopls, and ALE would
" start a second instance. govet and golangci-lint still report type errors
let g:ale_linters = {
    \'go': ['gofmt', 'golangci-lint', 'govet'],
    \'json': ['jsonlint'],
    \'javascript': ['eslint'],
    \'typescript': ['eslint'],
    \'python': ['pycodestyle'],
    \}

let g:ale_fixers = {
    \'javascript': ['eslint'],
    \'typescript': ['eslint'],
    \'python': ['autopep8'],
    \}


"                     [ vim-go ]
let g:go_template_autocreate = 0


"                     [ vim-alloy ]
let g:alloy_fmt_on_save = 0


"                     [ copilot ]
let g:copilot_enabled = 0 " Disable by default for any files
nnoremap <leader>tc :let g:copilot_enabled = !g:copilot_enabled<CR>:echo "Copilot: " . (g:copilot_enabled ? "ON" : "OFF")<CR>
