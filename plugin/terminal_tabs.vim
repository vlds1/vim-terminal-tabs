" vim-terminal-tabs - tabs for vim-floaterm terminals
" Maintainer: vlds1 <https://github.com/vlds1/vim-terminal-tabs>
" License:    MIT

if exists('g:loaded_terminal_tabs') || &compatible
  finish
endif
if !has('patch-8.2.1978') && !has('nvim-0.5')
  echohl WarningMsg
  echomsg 'vim-terminal-tabs: requires Vim 8.2.1978+ or Neovim 0.5+'
  echohl None
  finish
endif
let g:loaded_terminal_tabs = 1

command! -bar -count TerminalTabToggle call terminal_tabs#toggle(<count>)
command! -bar TerminalTabNew   call terminal_tabs#new()
command! -bar TerminalTabClose call terminal_tabs#close()
command! -bar TerminalTabNext  call terminal_tabs#next()
command! -bar TerminalTabPrev  call terminal_tabs#prev()
command! -nargs=? TerminalTabRename call terminal_tabs#rename(<q-args>)
command! -bar -nargs=? -complete=custom,terminal_tabs#complete TerminalTabs call terminal_tabs#switch(<q-args>)

function! s:highlights() abort
  highlight default link TerminalTabSel  TabLineSel
  highlight default link TerminalTab     TabLine
  highlight default link TerminalTabFill TabLineFill
endfunction
call s:highlights()

" vim-airline would otherwise take over the terminal's status line: its exclude list checks only the
" current window. A status line function returning -1 makes airline skip a window; it must run before
" airline's own terminal extension. airline fills its inactive list from the second name when it loads.
" With the tabs off, airline gets the terminal's status line back, as without this plugin.
function! s:airline_skip(builder, context) abort
  return getbufvar(a:context.bufnr, '&filetype') ==# 'floaterm' && get(g:, 'terminal_tabs_enabled', 1) ? -1 : 0
endfunction
for s:name in ['airline_statusline_funcrefs', 'airline_inactive_statusline_funcrefs', 'airline_inactive_funcrefs']
  let g:{s:name} = get(g:, s:name, [])
  if index(g:{s:name}, function('s:airline_skip')) < 0
    call insert(g:{s:name}, function('s:airline_skip'))
  endif
endfor
unlet s:name

function! s:require_floaterm() abort
  if exists(':FloatermNew') != 2
    echohl WarningMsg
    echomsg 'vim-terminal-tabs: requires vim-floaterm, https://github.com/voldikss/vim-floaterm'
    echohl None
  endif
endfunction

augroup terminal_tabs
  autocmd!
  autocmd User FloatermOpen call terminal_tabs#on_open()
  autocmd User FloatermOpen call s:map_terminal_window()
  autocmd ColorScheme * call s:highlights()
  " The window the cursor was in before a terminal, to return to when the terminal goes away
  autocmd WinLeave * if &filetype !=# 'floaterm' | let t:terminal_tabs_origin = win_getid() | endif
  autocmd WinLeave * if &filetype ==# 'floaterm' | call terminal_tabs#on_leave() | endif
augroup END

" Plugins load in any order, so look for vim-floaterm only once Vim has started
if v:vim_did_enter
  call s:require_floaterm()
else
  autocmd terminal_tabs VimEnter * ++once call s:require_floaterm()
endif

function! s:map_keys(mode, user, defaults, ...) abort
  let buffer = a:0 && a:1 ? '<buffer>' : ''
  let commands = {'toggle': 'TerminalTabToggle', 'new': 'TerminalTabNew', 'close': 'TerminalTabClose', 'next': 'TerminalTabNext', 'prev': 'TerminalTabPrev', 'rename': 'TerminalTabRename', 'tabs': 'TerminalTabs'}
  for [action, command] in items(commands)
    let keys = get(a:user, action, get(a:defaults, action, ''))
    for key in type(keys) == v:t_list ? keys : [keys]
      " Default keys never replace a mapping the user already has
      if !empty(key) && (has_key(a:user, action) || empty(maparg(key, a:mode)))
        execute a:mode . 'noremap <silent>' . buffer key '<Cmd>' . command . '<CR>'
      endif
    endfor
  endfor
endfunction

if !get(g:, 'terminal_tabs_no_mappings', 0)
  call s:map_keys('n', get(g:, 'terminal_tabs_mappings', {}),
        \ {'new': '<Leader>tn', 'close': '<Leader>tx', 'next': '<Leader>tl', 'prev': '<Leader>th', 'rename': '<Leader>tr', 'tabs': '<Leader>tt'})
  " No defaults in Terminal mode: any key taken there is lost to the shell
  call s:map_keys('t', get(g:, 'terminal_tabs_terminal_mappings', {}), {})
endif

" Terminal mode keys also work in the terminal window after leaving Terminal mode (CTRL-\ CTRL-N)
function! s:map_terminal_window() abort
  if !get(g:, 'terminal_tabs_no_mappings', 0)
    call s:map_keys('n', get(g:, 'terminal_tabs_terminal_mappings', {}), {}, 1)
  endif
endfunction
