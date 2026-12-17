set background=dark
syntax enable
if exists('+termguicolors')
    set termguicolors
endif
try
    colorscheme habamax
catch
    colorscheme desert
endtry
highlight Normal guibg=NONE ctermbg=NONE
highlight NonText guibg=NONE ctermbg=NONE
highlight EndOfBuffer guibg=NONE ctermbg=NONE
highlight SignColumn guibg=NONE ctermbg=NONE
highlight LineNr guibg=NONE ctermbg=NONE
highlight CursorLine guibg=NONE ctermbg=NONE
highlight CursorLineNr guibg=NONE ctermbg=NONE
highlight Search ctermfg=0 ctermbg=11 guifg=#161616 guibg=#d7af5f
highlight IncSearch ctermfg=0 ctermbg=14 guifg=#161616 guibg=#87d7d7
set number cursorline showcmd showmatch scrolloff=5 sidescrolloff=5
set tabstop=4 shiftwidth=4 softtabstop=4 expandtab autoindent smartindent
set hlsearch incsearch ignorecase smartcase
set encoding=utf-8 backspace=indent,eol,start hidden wildmenu
let mapleader=' '
nnoremap <silent> <Esc><Esc> :nohlsearch<CR>
nnoremap <silent> <leader>n :set number!<CR>
set pastetoggle=<F2>
function! CopyOSC52() abort
    let l:data = system('base64 -w0', getreg('"'))
    if v:shell_error == 0
        call writefile(["\e]52;c;" . l:data . "\x07"], '/dev/tty', 'b')
    endif
endfunction
xnoremap <silent> <leader>y y:<C-U>call CopyOSC52()<CR>
nnoremap <silent> <leader>y yy:call CopyOSC52()<CR>
