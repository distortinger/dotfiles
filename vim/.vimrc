" ~/.vimrc

"===========================================================================
" Colors
"===========================================================================
" Highlights (same as in tmux and the prompt, with their number in brackets)
let s:c_frame = '#585858' " gray (240): brackets, lines, window borders
let s:c_ok    = '#87d787' " green (114): ❯ in normal mode
let s:c_path  = '#5fafff' " blue (75): file name, current line number, current window
let s:c_git   = '#d787d7' " purple (176): mode name
let s:c_warn  = '#ffaf5f' " orange (215): ❯ in other modes, unsaved changes, messages
let s:c_err   = '#ff5f5f' " red (203): errors, read-only files
let s:c_time  = '#ffd787' " yellow (222): cursor position

" Backgrounds and Text
let s:c_bg  = '#000000' " black: text on bright highlights
let s:c_bar = '#1c1c1c' " near black: status line, menus, current line
let s:c_sel = '#424242' " dark gray: selection, search matches, whitespace
let s:c_fg  = '#eaeaea' " white: main text
let s:c_dim = '#969896' " light gray: line numbers, other windows, file type

" Helper: colors one or more parts of the screen
function! s:Color(groups, text, background, style = 'NONE') abort
    for l:group in split(a:groups)
        execute 'highlight' l:group 'guifg=' .. a:text 'guibg=' .. a:background 'cterm=' .. a:style
    endfor
endfunction

"===========================================================================
" Terminal
"===========================================================================
" Colors
set termguicolors " full color range (24-bit)

" Responsiveness
set ttimeoutlen=10 " no delay after Esc

" Focus Events
let &t_fe = "\e[?1004h" " tell Vim when its pane gets focus, also inside tmux
let &t_fd = "\e[?1004l" " turn that off on exit

" Cursor Shape
let &t_SI = "\e[5 q" " insert mode: bar
let &t_SR = "\e[3 q" " replace mode: underline
let &t_EI = "\e[1 q" " other modes: block

" Bell
set belloff=all " no beeps

"===========================================================================
" General
"===========================================================================
" File Types
filetype plugin indent on " settings and indentation for each language
syntax on                 " color the code

" Packages
packadd! editorconfig " follow the project's .editorconfig
packadd! comment      " gcc comments a line, gc a selection
packadd! matchit      " % also jumps between if and fi, or HTML tags

" Mouse
set mouse=a      " click, scroll and drag
set ttymouse=sgr " make dragging work inside tmux

" History
set history=1000 " commands and searches to remember

" Splits
set splitbelow " :split opens below, like in tmux
set splitright " :vsplit opens on the right, like in tmux

"===========================================================================
" Files
"===========================================================================
" Reloading
set autoread " load changes made by other programs

" Switching
set hidden " open another file without saving this one first

" Undo
call mkdir($HOME .. '/.vim/undo', 'p', 0700) " create the folder if needed
set undodir=~/.vim/undo                      " keep the undo history there
set undofile                                 " undo still works after reopening a file

" Swap Files
call mkdir($HOME .. '/.vim/swap', 'p', 0700) " create the folder if needed
set directory=~/.vim/swap//                  " keep recovery files there, not next to yours

"===========================================================================
" Editing
"===========================================================================
" Indentation
set expandtab    " Tab inserts spaces
set tabstop=4    " a tab is 4 columns wide
set shiftwidth=4 " an indent is 4 columns
set smarttab     " Backspace removes a whole indent
set autoindent   " a new line keeps the indent

" Joining Lines
set nojoinspaces " J adds one space after a period, not two

"===========================================================================
" Search
"===========================================================================
" Matching
set ignorecase " ignore upper and lower case
set smartcase  " unless you type a capital letter

" Results
set incsearch    " jump to the match while typing
set hlsearch     " highlight all matches
set shortmess-=S " show the number of matches

"===========================================================================
" Copying
"===========================================================================
" Clipboard: y copies to the desktop too (paste from it with Ctrl+Shift+v)
augroup vimrc_clipboard
    autocmd!
    if !empty($WAYLAND_DISPLAY) && executable('wl-copy')
        autocmd TextYankPost * if v:event.operator ==# 'y' | silent call system('wl-copy', v:event.regcontents) | endif
    endif
augroup END

" Mouse Selection: copy on release, keep the selection
xnoremap <LeftRelease> <LeftRelease>ygv

"===========================================================================
" Key Bindings
"===========================================================================
" Reload: \r
nnoremap <Leader>r <Cmd>source $MYVIMRC <Bar> redraw <Bar> echo 'vimrc reloaded'<CR>

" Go to File: Alt+p, like in VSCode
execute "set <M-p>=\ep"
nnoremap <M-p> <Cmd>FZF<CR>

" Comment: Ctrl+/, like in VSCode
nmap <C-_> gcc
xmap <C-_> gc

" Clear Search Highlight: Ctrl+l
nnoremap <C-l> <Cmd>nohlsearch<CR><C-l>

"===========================================================================
" Appearance: Text
"===========================================================================
" Theme
colorscheme unokai          " Monokai, like VSCode and Sublime
highlight Normal guibg=NONE " keep the terminal's background

" Theme Fixes (to match VSCode's Monokai)
highlight Statement cterm=NONE          " keywords: not bold
highlight Type guifg=#66d9ef cterm=NONE " types: blue, not bold
highlight! link pythonBuiltin Type      " Python's int, len, print: blue

" Line Wrapping
set linebreak   " wrap long lines between words
set breakindent " wrapped lines keep the indent

" Whitespace
set list                                    " show spaces and tabs
set listchars=tab:→\ ,space:·,nbsp:␣        " as dots and arrows, like VSCode
call s:Color('SpecialKey', s:c_sel, 'NONE') " barely visible

"===========================================================================
" Appearance: Lines
"===========================================================================
" Line Numbers
set number                                                      " real number on the current line
set relativenumber                                              " distance from it on the others
call s:Color('LineNr LineNrAbove LineNrBelow', s:c_dim, 'NONE') " other lines
call s:Color('CursorLineNr', s:c_path, s:c_bar, 'bold')         " current line

" Current Line
set cursorline                              " highlight it
call s:Color('CursorLine', 'NONE', s:c_bar) " background only

" Scrolling
set scrolloff=5 " keep 5 lines visible above and below the cursor

"===========================================================================
" Appearance: Status Line
"===========================================================================
" Base
set laststatus=2                               " always visible
set noshowmode                                 " no -- INSERT --, the mode is shown below
call s:Color('StatusLine', s:c_fg, s:c_bar)    " current window
call s:Color('StatusLineNC', s:c_dim, s:c_bar) " other windows
let s:line = ''                                " filled in by the parts below
function! StatusLine() abort
    return g:statusline_winid == win_getid() ? s:line : ' %<%f%{&modified ? " +" : ""}'
endfunction
set statusline=%!StatusLine() " all parts in the current window, only the file in others

" Left: (mode)─❯
call s:Color('StlFrame', s:c_frame, s:c_bar)       " brackets and line
call s:Color('StlMode', s:c_git, s:c_bar)          " mode name
call s:Color('StlOk', s:c_ok, s:c_bar, 'bold')     " ❯ in normal mode
call s:Color('StlWarn', s:c_warn, s:c_bar, 'bold') " ❯ in other modes
let g:mode_names = {
            \ 'n': 'normal', 'i': 'insert', 'R': 'replace', 'c': 'command', 't': 'terminal',
            \ 'v': 'visual', 'V': 'visual line', "\<C-v>": 'visual block' }
let s:line ..= ' %#StlFrame#(%#StlMode#%{get(g:mode_names, mode(), mode())}%#StlFrame#)─'
let s:line ..= '%{%mode() ==# "n" ? "%#StlOk#" : "%#StlWarn#"%}❯ '

" File
call s:Color('StlPath', s:c_path, s:c_bar, 'bold')         " file name
call s:Color('StlErr', s:c_err, s:c_bar)                   " read-only
let s:line ..= '%#StlPath#%<%f '                           " file name
let s:line ..= '%#StlWarn#%{&modified ? "+ " : ""}'        " + unsaved changes
let s:line ..= '%#StlErr#%{&readonly ? "read-only " : ""}' " only for read-only files

" Right
call s:Color('StlDim', s:c_dim, s:c_bar)                             " file type
call s:Color('StlTime', s:c_time, s:c_bar)                           " position
let s:line ..= '%=%#StlWarn#%{&fileformat ==# "dos" ? "dos  " : ""}' " only with Windows line endings
let s:line ..= '%#StlDim#%{&filetype}  %P  '                         " file type, how far down
let s:line ..= '%#StlTime#%l:%v '                                    " line:column

"===========================================================================
" Appearance: Windows
"===========================================================================
" Borders
set fillchars=vert:│,eob:\                     " unbroken line, no ~ below the last line
call s:Color('VertSplit', s:c_path, 'NONE')    " next to the current window
call s:Color('VertSplitNC', s:c_frame, 'NONE') " between other windows

" Tabs
call s:Color('TabLineSel', s:c_path, s:c_bar, 'bold') " current tab
call s:Color('TabLine TabLineFill', s:c_dim, s:c_bar) " other tabs

"===========================================================================
" Appearance: Selection and Search
"===========================================================================
" Selection
call s:Color('Visual', 'NONE', s:c_sel) " background only

" Search Matches
call s:Color('Search', s:c_fg, s:c_sel)               " all matches
call s:Color('CurSearch IncSearch', s:c_bg, s:c_warn) " current match

"===========================================================================
" Appearance: Menus
"===========================================================================
" Style
set wildoptions=pum " Tab in the command line opens a menu
set pumborder=round " border shape
set pumheight=12    " at most 12 rows

" Colors
call s:Color('Pmenu PmenuKind PmenuExtra', s:c_fg, s:c_bar)           " text and background
call s:Color('PmenuSel PmenuKindSel PmenuExtraSel', s:c_bg, s:c_path) " selected item
call s:Color('PmenuMatch', s:c_warn, s:c_bar)                         " letters you typed
call s:Color('PmenuMatchSel', s:c_bg, s:c_path, 'bold')               " letters you typed, selected item
call s:Color('PmenuBorder', s:c_frame, s:c_bar)                       " border
call s:Color('PmenuSbar', 'NONE', s:c_bar)                            " scroll bar
call s:Color('PmenuThumb', 'NONE', s:c_frame)                         " position in the scroll bar

"===========================================================================
" Appearance: Messages
"===========================================================================
call s:Color('ErrorMsg', s:c_err, 'NONE')                     " errors
call s:Color('WarningMsg MoreMsg Question', s:c_warn, 'NONE') " warnings and prompts
