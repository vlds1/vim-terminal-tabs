" vim-terminal-tabs - tabs for vim-floaterm terminals
" Maintainer: vlds1 <https://github.com/vlds1/vim-terminal-tabs>
" License:    MIT

function! terminal_tabs#on_open() abort
  call s:make_current(bufnr('%'))
  call s:set_statusline(win_getid())
endfunction

" A terminal comes back in the mode it was left in: floaterm's autoinsert would guess from the cursor
function! terminal_tabs#on_leave() abort
  call floaterm#config#set(bufnr('%'), 'autoinsert', s:mode())
endfunction

" Turn the tabs on or off; without an argument, the other way round. Off leaves one terminal, as with
" vim-floaterm alone; terminals already open stay and come back as tabs when they are turned on
function! terminal_tabs#switch(arg) abort
  if a:arg !~# '^\%(on\|off\)\=$'
    call s:error('expected on or off, got "' . a:arg . '"')
    return
  endif
  let g:terminal_tabs_enabled = empty(a:arg) ? !s:enabled() : a:arg ==# 'on'
  for win in getwininfo()
    if getbufvar(win.bufnr, '&filetype') ==# 'floaterm'
      call s:set_statusline(win.winid)
    endif
  endfor
  if exists('*airline#update_statusline')
    call airline#update_statusline()
  endif
  echo 'Terminal tabs ' . (s:enabled() ? 'on' : 'off')
endfunction

function! terminal_tabs#complete(...) abort
  return "on\noff"
endfunction

function! s:enabled() abort
  return get(g:, 'terminal_tabs_enabled', 1)
endfunction

" Actions that only make sense with several terminals do nothing while the tabs are off
function! s:off() abort
  if s:enabled()
    return 0
  endif
  echo 'Terminal tabs are off: :TerminalTabs turns them on'
  return 1
endfunction

" With the tabs off, the window gets back its own status line (vim-airline's, or the global one)
function! s:set_statusline(winid) abort
  if s:enabled()
    call win_execute(a:winid, 'setlocal statusline=%!terminal_tabs#statusline()')
  elseif getwinvar(a:winid, '&statusline') ==# '%!terminal_tabs#statusline()'
    call win_execute(a:winid, 'let &l:statusline = ""')
  endif
endfunction

" floaterm adds new terminals right after its current one, but only its own commands move that
" pointer; make it follow every terminal shown, so that a new tab opens next to the one on screen
function! s:make_current(bufnr) abort
  for _ in range(len(floaterm#buflist#gather()))
    if floaterm#buflist#curr() == a:bufnr
      return
    endif
    call floaterm#buflist#next()
  endfor
endfunction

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

" Hide the terminal on screen, or show one: termN for a count N, otherwise the one shown last
function! terminal_tabs#toggle(count) abort
  if !s:has_floaterm()
    return
  endif
  let n = !s:enabled() ? 0 : a:count > 0 ? a:count : v:count
  if n > 0
    let target = floaterm#terminal#get_bufnr('term' . n)
    if target <= 0
      call s:hide_shown()
      execute 'FloatermNew --name=term' . n
      return
    endif
  elseif empty(floaterm#buflist#gather())
    call s:open_new()
    return
  else
    let target = s:current()
  endif
  if target == bufnr('%')
    call s:hide_shown()
  else
    call s:show(target, s:mode())
  endif
endfunction

" New terminals get the first free name termN, so a count of N reaches them
function! terminal_tabs#new() abort
  if s:has_floaterm() && !s:off()
    call s:open_new()
  endif
endfunction

function! s:open_new() abort
  let names = map(floaterm#buflist#gather(), {_, bufnr -> getbufvar(bufnr, 'floaterm_name', '')})
  let n = 1
  while index(names, 'term' . n) >= 0
    let n += 1
  endwhile
  call s:hide_shown()
  execute 'FloatermNew --name=term' . n
endfunction

" Close the current terminal; if it was on screen, show its neighbour in its place, like browser tabs
function! terminal_tabs#close() abort
  if !s:has_floaterm()
    return
  endif
  let target = s:current()
  if target <= 0
    return
  endif
  let was_shown = bufwinnr(target) > 0
  let mode = s:mode()
  let back = s:back()
  let i = index(floaterm#buflist#gather(), target)
  execute target . 'FloatermKill'
  call win_gotoid(back)
  let rest = floaterm#buflist#gather()
  if was_shown && !empty(rest) && s:enabled()
    call s:show(rest[max([0, min([i, len(rest) - 1])])], mode)
  endif
endfunction

" Rename the current terminal; without a name, ask for it
function! terminal_tabs#rename(name) abort
  if !s:has_floaterm() || s:off()
    return
  endif
  let bufnr = s:current()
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

function! terminal_tabs#next() abort
  call s:step(1)
endfunction

function! terminal_tabs#prev() abort
  call s:step(-1)
endfunction

" Move along the tabs in the order they are shown
function! s:step(offset) abort
  if !s:has_floaterm() || s:off()
    return
  endif
  let terminals = floaterm#buflist#gather()
  if len(terminals) < 2
    return
  endif
  let i = max([0, index(terminals, s:current())])
  call s:show(terminals[(i + a:offset + len(terminals)) % len(terminals)], s:mode())
endfunction

" The current terminal: the one on screen, otherwise the one shown last
function! s:current() abort
  let shown = s:shown()
  if shown > 0
    return shown
  endif
  return floaterm#buflist#curr()
endfunction

function! s:shown() abort
  if &filetype ==# 'floaterm'
    return bufnr('%')
  endif
  let shown = filter(tabpagebuflist(), 'getbufvar(v:val, "&filetype") ==# "floaterm"')
  return empty(shown) ? -1 : shown[0]
endfunction

function! s:hide_shown() abort
  let shown = s:shown()
  if shown > 0
    let back = s:back()
    execute shown . 'FloatermHide'
    call win_gotoid(back)
  endif
endfunction

" The window to return to when the terminal on screen goes away: the one the cursor came from to the
" terminal (recorded on WinLeave). Left to itself, Vim moves the cursor to the leftmost window above,
" often a file tree. The previous window (wincmd p) can't be trusted: plugins hop through windows
function! s:back() abort
  return &filetype ==# 'floaterm' ? get(t:, 'terminal_tabs_origin', 0) : win_getid()
endfunction

" The mode of the terminal window the cursor is in, as floaterm's autoinsert value: '' outside a terminal
function! s:mode() abort
  if &filetype !=# 'floaterm'
    return ''
  endif
  return mode() ==# 't' ? 'always' : 'never'
endfunction

" Show a terminal in place of the one on screen, so that terminals never stack. Switching from
" a terminal keeps its mode (autoinsert from s:mode()); otherwise the terminal's own autoinsert decides
function! s:show(bufnr, autoinsert) abort
  if bufwinnr(a:bufnr) > 0
    execute bufwinnr(a:bufnr) . 'wincmd w'
    return
  endif
  call s:hide_shown()
  if empty(a:autoinsert)
    execute a:bufnr . 'FloatermShow'
    return
  endif
  let saved = floaterm#config#get(a:bufnr, 'autoinsert')
  call floaterm#config#set(a:bufnr, 'autoinsert', a:autoinsert)
  try
    execute a:bufnr . 'FloatermShow'
  finally
    call floaterm#config#set(a:bufnr, 'autoinsert', saved)
  endtry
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
