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

" Rename the terminal on screen (or the last used one); without a name, ask for it
function! terminal_tabs#rename(name) abort
  if !s:has_floaterm()
    return
  endif
  let bufnr = s:target()
  if bufnr <= 0
    call s:error('no terminal to rename')
    return
  endif
  let old = getbufvar(bufnr, 'floaterm_name', '')
  let name = a:name
  if empty(name)
    let name = input('Rename ' . (empty(old) ? bufnr : old) . ' to: ')
    redraw
  endif
  let name = trim(name)
  if empty(name) || name ==# old
    return
  endif
  " floaterm finds terminals by name, so names must stay unique
  if floaterm#terminal#get_bufnr(name) > 0
    call s:error('a terminal named "' . name . '" already exists')
    return
  endif
  call floaterm#config#set(bufnr, 'name', name)
  redrawstatus!
endfunction

function! s:target() abort
  if &filetype ==# 'floaterm'
    return bufnr('%')
  endif
  let shown = filter(map(range(1, winnr('$')), 'winbufnr(v:val)'), 'getbufvar(v:val, "&filetype") ==# "floaterm"')
  return empty(shown) ? floaterm#buflist#curr() : shown[0]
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
  call s:error('requires vim-floaterm, https://github.com/voldikss/vim-floaterm')
  return 0
endfunction

function! s:error(message) abort
  echohl ErrorMsg
  echomsg 'vim-terminal-tabs: ' . a:message
  echohl None
endfunction
