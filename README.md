# vim-terminal-tabs

Tabs for [vim-floaterm](https://github.com/voldikss/vim-floaterm) terminals: the terminal window's status line lists all terminals, the current one highlighted, and a few mappings create, close, switch and rename them.

![Three terminal tabs under the code: server, tests and git; the tests tab is shown](assets/terminal-tabs.png)

## Requirements

- Vim 8.2.1978+ or Neovim 0.5+
- [vim-floaterm](https://github.com/voldikss/vim-floaterm), required: the plugin adds tabs to its terminals. Without it, Vim shows a warning at startup.
- A split terminal window: `let g:floaterm_wintype = 'split'` (floating windows have no status line)

## Installation

[vim-plug](https://github.com/junegunn/vim-plug), both lines:

```vim
Plug 'voldikss/vim-floaterm'
Plug 'vlds1/vim-terminal-tabs'
```

[lazy.nvim](https://github.com/folke/lazy.nvim) installs vim-floaterm by itself:

```lua
{ "vlds1/vim-terminal-tabs" }
```

Native packages:

```sh
git clone https://github.com/voldikss/vim-floaterm ~/.vim/pack/plugins/start/vim-floaterm
git clone https://github.com/vlds1/vim-terminal-tabs ~/.vim/pack/plugins/start/vim-terminal-tabs
vim -u NONE -N -c 'packloadall | helptags ALL' -c q
```

To turn the plugin off, remove its line and settings: vim-floaterm terminals work as before.

## Usage

| Keys | In the terminal, optional | Command | Action |
|---|---|---|---|
| — | — | `:[N]TerminalTabToggle` | hide the terminal on screen or show the one shown last; with a count N, terminal `termN` |
| `<leader>tn` | `Alt+n` | `:TerminalTabNew` | open a new terminal in place of the visible one |
| `<leader>tx` | `Alt+x` | `:TerminalTabClose` | close the current terminal, show the tab next to it in its place |
| `<leader>tl` | `Alt+l` | `:TerminalTabNext` | next terminal |
| `<leader>th` | `Alt+h` | `:TerminalTabPrev` | previous terminal |
| `<leader>tr` | `Alt+r` | `:TerminalTabRename [name]` | rename the terminal on screen; without a name, asks for it |
| `<leader>tt` | — | `:TerminalTabs [on\|off]` | turn the tabs off, or on again |

The `<leader>` keys work in normal mode. Inside a terminal, keys go to the shell: leave Terminal mode first (`<C-\><C-n>`), or turn on the Alt keys from the second column, which are off by default (see [Configuration](#configuration)). On macOS, Alt is Option: enable "Use Option as Meta key" in Terminal or "Option key: Esc+" in iTerm2.

`:TerminalTabToggle` has no default key: map it in place of `:FloatermToggle` (see below). A count picks a terminal by number, `2<C-\>` shows `term2`, opening it if needed; without a count the tab you were on comes back. New terminals get the first free name of `term1`, `term2`, ….

Each terminal comes back in the mode it was left in: hidden in Terminal mode, it shows in Terminal mode; hidden in Normal mode, in Normal mode. Switching from one terminal to another keeps the mode: from Terminal mode the next terminal is in Terminal mode, from Normal mode in Normal mode. vim-floaterm's `g:floaterm_autoinsert` decides only for a new terminal.

When the terminal is hidden or its last tab is closed, the cursor goes back to the window it came from, not to whichever window Vim picks (often a file tree on the left).

With the tabs off there is one terminal, as with vim-floaterm alone: the status line is the usual one, `:TerminalTabToggle` hides and shows that terminal and ignores a count, and the keys for new, next, previous and rename do nothing. Terminals already open stay and come back as tabs when the tabs are turned on. The mode and the cursor are kept as with the tabs on.

## Configuration

```vim
" Keys per action: a string, a list, or '' for none; actions left out keep the defaults
let g:terminal_tabs_mappings = {'toggle': '<C-\>', 'new': ['<Leader>tn', '<F5>'], 'close': ''}

" Keys inside the terminal (terminal mode, and normal mode in the terminal window); same format;
" none by default, since keys taken there no longer reach the shell
let g:terminal_tabs_terminal_mappings = {'toggle': '<C-\>', 'new': '<M-n>', 'close': '<M-x>', 'next': '<M-l>', 'prev': '<M-h>', 'rename': '<M-r>'}
" Vim only, for terminals that send Alt+key as Esc followed by the key (most do)
execute "set <M-n>=\en <M-x>=\ex <M-l>=\el <M-h>=\eh <M-r>=\er"
" In Vim, <C-\> taken in the terminal also takes over <C-\><C-n>: leave Terminal mode with another key
tnoremap <C-n> <C-\><C-n>

" No mappings at all
let g:terminal_tabs_no_mappings = 1

" Start with the tabs off; :TerminalTabs turns them on
let g:terminal_tabs_enabled = 0

" Colors; by default they link to TabLineSel, TabLine and TabLineFill
highlight TerminalTabSel guifg=#282828 guibg=#83a598 gui=bold
highlight TerminalTab guifg=#a89984 guibg=#3c3836
highlight TerminalTabFill guibg=#3c3836
```

While the tabs are on, vim-airline is told to leave the terminal's status line alone, which it would otherwise replace with its own. With another status-line plugin, exclude the floaterm filetype there.

Full reference: `:help terminal-tabs`.

## License

[MIT](LICENSE)
