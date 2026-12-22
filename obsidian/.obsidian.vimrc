" .obsidian.vimrc
" === CREATE HEADINGS ===
" --- Create Heading ---
nnoremap \h o######<Space><Esc>h

" --- Create Heading 3 ---
nnoremap \1h o###<Space><Esc>h
" --- Create Heading 4 ---
nnoremap \2h o####<Space><Esc>h
" --- Create Heading 6 ---
nnoremap \3h o######<Space><Esc>h

" === CREATE CHECKBOXES ===
" --- Create Checkbox ---
nnoremap \c o-<Space>[<Space>]<Space>**<Esc>h

" --- Create One Checkbox ---
nnoremap \1c o-<Space>[<Space>]<Space>**<Esc>h

" === CHECK CHECKBOXES ===
" --- Check Checkbox ---
nnoremap \x ^f[lrx<Esc>j^

" === CREATE CODE SNIPPETS ===
" --- Create Code Snippet ---
nnoremap \` o```<Esc>o```<Esc>k$
