# vim-terminal-tabs

Tabs for [vim-floaterm](https://github.com/voldikss/vim-floaterm) terminals: the terminal window's status line lists all terminals, the current one highlighted, and a few mappings create, close and switch them.

```
 term1  term2  term3
```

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
vim -u NONE -c 'packloadall | helptags ALL' -c q
```

To turn the plugin off, remove its line: vim-floaterm terminals work as before.

## Usage

| Keys | Command | Action |
|---|---|---|
| `<leader>tn` | `:TerminalTabNew` | open a new terminal in place of the visible one |
| `<leader>tx` | `:TerminalTabClose` | close the current terminal, show another one in its place |
| `<leader>tl` | `:TerminalTabNext` | next terminal |
| `<leader>th` | `:TerminalTabPrev` | previous terminal |
| `<leader>tr` | `:TerminalTabRename [name]` | rename the terminal on screen; without a name, asks for it |

The mappings work in normal mode; in a terminal, press `<C-\><C-n>` first, or set keys for terminal mode (see below). New terminals get the first free name of `term1`, `term2`, …, so `:FloatermToggle term2` reaches the second one.

## Configuration

```vim
" Keys per action: a string, a list, or '' for none; actions left out keep the defaults
let g:terminal_tabs_mappings = {'new': ['<Leader>tn', '<F5>'], 'close': ''}

" Keys in terminal mode, same format; none by default, since keys taken there no longer reach the shell
let g:terminal_tabs_terminal_mappings = {'new': '<M-n>', 'close': '<M-x>', 'next': '<M-l>', 'prev': '<M-h>', 'rename': '<M-r>'}
" Vim only, for terminals that send Alt+key as Esc followed by the key (most do)
execute "set <M-n>=\en <M-x>=\ex <M-l>=\el <M-h>=\eh <M-r>=\er"

" No mappings at all
let g:terminal_tabs_no_mappings = 1

" Colors; by default they link to TabLineSel, TabLine and TabLineFill
highlight TerminalTabSel guifg=#282828 guibg=#83a598 gui=bold
highlight TerminalTab guifg=#a89984 guibg=#3c3836
highlight TerminalTabFill guibg=#3c3836
```

The plugin excludes the floaterm filetype from vim-airline, which would otherwise replace the tabs. With another status-line plugin, exclude the floaterm filetype there.

Full reference: `:help terminal-tabs`.

## License

[MIT](LICENSE)
