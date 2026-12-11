" vim-terminal-tabs - tabs for vim-floaterm terminals
" Maintainer: vlds1 <https://github.com/vlds1/vim-terminal-tabs>
" License:    MIT

function! terminal_tabs#statusline() abort
  let current = winbufnr(g:statusline_winid)
  let line = ''
  for bufnr in floaterm#buflist#gather()
    let name = getbufvar(bufnr, 'floaterm_name', '')
    let label = substitute(empty(name) ? bufnr : name, '%', '%%', 'g')
    let line .= (bufnr == current ? '%#TerminalTabSel#' : '%#TerminalTab#') . ' ' . label . ' '
  endfor
  return line . '%#TerminalTabFill#'
endfunction

" New terminals get the first free name termN, so :FloatermToggle termN reaches them
function! terminal_tabs#new() abort
  if !s:has_floaterm()
    return
  endif
  let names = map(floaterm#buflist#gather(), {_, bufnr -> getbufvar(bufnr, 'floaterm_name', '')})
  let n = 1
  while index(names, 'term' . n) >= 0
    let n += 1
  endwhile
  call s:hide_current()
  execute 'FloatermNew --name=term' . n
endfunction

" Close the current terminal; if it was on screen, show another one in its place
function! terminal_tabs#close() abort
  if !s:has_floaterm()
    return
  endif
  let was_visible = &filetype ==# 'floaterm'
  FloatermKill
  if was_visible && !empty(floaterm#buflist#gather())
    FloatermShow
  endif
endfunction

function! terminal_tabs#next() abort
  call s:switch('FloatermNext')
endfunction

function! terminal_tabs#prev() abort
  call s:switch('FloatermPrev')
endfunction

function! s:switch(command) abort
  if !s:has_floaterm() || len(floaterm#buflist#gather()) < 2
    return
  endif
  call s:hide_current()
  execute a:command
endfunction

" Hide the visible terminal first so that terminals replace each other instead of stacking
function! s:hide_current() abort
  if &filetype ==# 'floaterm'
    FloatermHide
  endif
endfunction

function! s:has_floaterm() abort
  if exists(':FloatermNew') == 2
    return 1
  endif
  echohl ErrorMsg
  echomsg 'vim-terminal-tabs: vim-floaterm is not installed'
  echohl None
  return 0
endfunction
