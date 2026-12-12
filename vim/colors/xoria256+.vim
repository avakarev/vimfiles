runtime colors/xoria256.vim
let g:colors_name = "xoria256+"

" most important
highlight User1 ctermfg=249 guifg=#b2b2b2 ctermbg=239 guibg=#4e4e4e cterm=bold gui=bold
" less important
highlight User2 ctermfg=235 guifg=#262626 ctermbg=239 guibg=#4e4e4e cterm=bold gui=bold
" background
highlight User3 ctermfg=234 guifg=#1c1c1c ctermbg=239 guibg=#4e4e4e cterm=bold gui=bold
" status lines of current window
highlight StatusLine   ctermfg=234  guifg=#1c1c1c ctermbg=239 guibg=#4e4e4e cterm=bold gui=bold
" status lines of not-current windows
highlight StatusLineNC ctermfg=237 guifg=#3a3a3a ctermbg=235 guibg=#3a3a3a cterm=none gui=none
" status of current line number
highlight CursorLineNr term=none cterm=none gui=none
" invisible characters 'eol', 'extends' and 'precedes' (see 'listchars') in
" the same green xoria256 uses for SpecialKey ('nbsp', 'tab', 'trail'),
" instead of its grey
highlight NonText ctermfg=77 guifg=#5fdf5f
" 'colorcolumn' (set in gvimrc): in the GUI use the same grey as the
" terminal's ctermbg=235 (#262626) instead of xoria256's #2c2d27
highlight ColorColumn guibg=#262626

let WATCHDOG_COLORS_LOADED = 1
