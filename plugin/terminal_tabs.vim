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

function! s:highlights() abort
  highlight default link TerminalTabSel  TabLineSel
  highlight default link TerminalTab     TabLine
  highlight default link TerminalTabFill TabLineFill
endfunction
call s:highlights()

" vim-airline would otherwise replace the terminal window's status line with its own
let g:airline_exclude_filetypes = get(g:, 'airline_exclude_filetypes', [])
if index(g:airline_exclude_filetypes, 'floaterm') < 0
  call add(g:airline_exclude_filetypes, 'floaterm')
endif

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
  autocmd ColorScheme * call s:highlights()
augroup END

" Plugins load in any order, so look for vim-floaterm only once Vim has started
if v:vim_did_enter
  call s:require_floaterm()
else
  autocmd terminal_tabs VimEnter * ++once call s:require_floaterm()
endif

function! s:map_keys(mode, user, defaults) abort
  let commands = {'toggle': 'TerminalTabToggle', 'new': 'TerminalTabNew', 'close': 'TerminalTabClose', 'next': 'TerminalTabNext', 'prev': 'TerminalTabPrev', 'rename': 'TerminalTabRename'}
  for [action, command] in items(commands)
    let keys = get(a:user, action, get(a:defaults, action, ''))
    for key in type(keys) == v:t_list ? keys : [keys]
      " Default keys never replace a mapping the user already has
      if !empty(key) && (has_key(a:user, action) || empty(maparg(key, a:mode)))
        execute a:mode . 'noremap <silent>' key '<Cmd>' . command . '<CR>'
      endif
    endfor
  endfor
endfunction

if !get(g:, 'terminal_tabs_no_mappings', 0)
  call s:map_keys('n', get(g:, 'terminal_tabs_mappings', {}),
        \ {'new': '<Leader>tn', 'close': '<Leader>tx', 'next': '<Leader>tl', 'prev': '<Leader>th', 'rename': '<Leader>tr'})
  " No defaults in Terminal mode: any key taken there is lost to the shell
  call s:map_keys('t', get(g:, 'terminal_tabs_terminal_mappings', {}), {})
endif
