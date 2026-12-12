set lines=30 columns=120 " Size of MacVim window
set linespace=0          " Number of pixel lines inserted between characters

set guioptions-=m " Do not display menu
set guioptions-=T " Do not display toolbar
set guioptions-=r " Do not display right-hand scrollbar
set guioptions-=L " Do not display left-hand scrollbar
set guioptions-=b " Do not display bottom (horizontal) scrollbar

set guicursor+=a:blinkon0 " Switch off blinking for all modes, keep per-mode shapes

" to get font catalog, run `:set guifont=*`
if has("linux")
    set guifont=DejaVu\ Sans\ Mono\ 11
elseif has("gui_macvim")
    " set guifont=Monaco:h14
    " set guifont=Menlo:h14
    " set guifont=PragmataPro\ Mono:h14
    " set guifont=Anonymous\ Pro\ for\ Powerline:h14
    " set guifont=Cousine\ for\ Powerline:h14
    " set guifont=DejaVu\ Sans\ Mono\ for\ Powerline:h14
    " set guifont=Droid\ Sans\ Mono\ for\ Powerline:h15
    " set guifont=Droid\ Sans\ Mono\ Dotted\ for\ Powerline:h15
    " set guifont=Droid\ Sans\ Mono\ Slashed\ for\ Powerline:h15
    set guifont=Fira\ Code:h15
    " set guifont=Fira\ Mono\ for\ Powerline:h15
    " set guifont=Fira\ Mono\ Medium\ for\ Powerline:h15
    " set guifont=Inconsolata\ for\ Powerline:h15
    " set guifont=Inconsolata-dz\ for\ Powerline:h15
    " set guifont=Inconsolata-g\ for\ Powerline:h15
    " set guifont=Liberation\ Mono\ for\ Powerline:h15
    " set guifont=Meslo\ LG\ L\ DZ\ for\ Powerline:h15
    " set guifont=Meslo\ LG\ L\ for\ Powerline:h15
    " set guifont=Meslo\ LG\ M\ DZ\ for\ Powerline:h15
    " set guifont=Meslo\ LG\ M\ for\ Powerline:h15
    " set guifont=Meslo\ LG\ S\ DZ\ for\ Powerline:h15
    " set guifont=Meslo\ LG\ S\ for\ Powerline:h15
    " set guifont=monofur\ for\ Powerline:h18
    " set guifont=Monospace:h15
    " set guifont=Roboto\ Mono\ for\ Powerline:h14
    " set guifont=Roboto\ Mono\ Light\ for\ Powerline:h14
    " set guifont=Roboto\ Mono\ Medium\ for\ Powerline:h14
    " set guifont=Roboto\ Mono\ Thin\ for\ Powerline:h14
    " set guifont=Source\ Code\ Pro\ for\ Powerline:h15
    " set guifont=Ubuntu\ Mono\ derivative\ Powerline:h18
    " set macligatures
endif

set colorcolumn=80
highlight ColorColumn guibg=#262626

set mousefocus " Focus follows mouse: the window under the pointer becomes current

if has('gui_macvim')
    " Cmd+Enter toggles fullscreen. In Insert mode <C-o> keeps you there
    nnoremap <D-CR> :set fullscreen!<Bar> set fullscreen?<CR>
    xnoremap <D-CR> <Esc>:set fullscreen!<Bar> set fullscreen?<CR>
    inoremap <D-CR> <C-o>:set fullscreen!<Bar> set fullscreen?<CR>
endif

" GUI tab labels, same as the terminal tabline. MyTabLabel() is in vimrc;
" v:lnum is the number of the tab being labeled
set guitablabel=%{MyTabLabel(v:lnum)}

" Addionaly to <leader>+num from vimrc, map Cmd+num for switching to tab by number
noremap <D-1> 1gt
noremap <D-2> 2gt
noremap <D-3> 3gt
noremap <D-4> 4gt
noremap <D-5> 5gt
noremap <D-6> 6gt
noremap <D-7> 7gt
noremap <D-8> 8gt
noremap <D-9> 9gt
