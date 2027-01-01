# Emacs

A beginner's guide to this setup. Config in `emacs/.emacs.d`, adapted from [rexim/dotfiles](https://github.com/rexim/dotfiles). `emacs` opens the app, and `emacs -nw` runs it inside the terminal.

## Start here

1. Run `emacs` (or `emacs notes.txt` to open a file).
2. Press `C-h t` for the built-in tutorial.
3. If you get stuck, press `C-g` to cancel.

## How to read keys

| Written | Press |
| --- | --- |
| `C-x` | hold Control, press `x` |
| `M-x` | hold left Option (or Command, in the app), press `x` (or press `Esc`, then `x`) |
| `C-x C-s` | Control+`x`, then Control+`s` |
| `C-x b` | Control+`x`, release, then `b` |
| `S-<left>` | hold Shift, press the left arrow |

## Words Emacs uses

| Word | Meaning |
| --- | --- |
| buffer | an open file (or other text) |
| window | a split inside Emacs |
| frame | what other apps call a window |
| point | the cursor |
| mark, region | where a selection starts, the selected text |
| kill, yank | cut, paste |
| minibuffer | the line at the bottom where you answer prompts |
| mode | behavior for a file type or feature |

## Everyday keys

### Files and buffers

| Keys | Action |
| --- | --- |
| `C-x C-f` | open or create a file |
| `C-x C-s` | save |
| `C-x b` | switch buffer |
| `C-x C-b` | list buffers |
| `C-x k` | close a buffer |
| `C-x C-c` | quit (answer `y`) |

### Moving

| Keys | Action |
| --- | --- |
| `C-f`, `C-b` | right, left |
| `C-n`, `C-p` | down, up |
| `C-a`, `C-e` | start, end of line |
| `M-f`, `M-b` | forward, back one word |
| `C-v`, `M-v` | page down, page up |
| `M-<`, `M->` | top, bottom of file |

Arrow keys work too. Inside tmux, press `C-a` twice, because `C-a` is the tmux prefix.

### Editing

| Keys | Action |
| --- | --- |
| `C-SPC` | start selecting, like `v` in Vim |
| `M-w` | copy |
| `C-w` | cut |
| `C-y` | paste |
| `M-w`, `C-w` with nothing selected | copy, cut the whole line |
| `M-y` | after pasting, swap in an older copy |
| `C-k` | cut to end of line |
| `C-/` | undo |
| `M-p`, `M-n` | move the line up, down |

### Text size

| Keys | Action |
| --- | --- |
| `C-x C-=`, `C-x C--` | bigger, smaller in this buffer |
| `C-x C-0` | reset |
| `C-=`, `C--` | bigger, smaller everywhere (app only) |
| `C-0` | reset everywhere |

To change it for good, edit `rc/font-size` in `init.el`.

### Search and replace

| Keys | Action |
| --- | --- |
| `C-s`, `C-r` | search forward, backward (repeat for the next match) |
| `M-%` | replace, asking each time (`y` yes, `n` no, `!` all) |

### Splits

| Keys | Action |
| --- | --- |
| `C-x 2` | split top and bottom |
| `C-x 3` | split left and right |
| `C-x o` | go to the other split |
| `S-<left>`, `S-<right>`, `S-<up>`, `S-<down>` | go to the split in that direction |
| `C-x 0` | close this split |
| `C-x 1` | keep only this split |

### Help

| Keys | Action |
| --- | --- |
| `C-h k`, then a key | what that key does |
| `C-h f` | describe a function |
| `C-h v` | describe a variable |
| `C-h m` | keys for the current mode |
| `M-x` | run any command by name |

## Neovim-style keys

`C-c` stands in for your Neovim `Space` leader.

| Emacs | Neovim | Action |
| --- | --- | --- |
| `C-c p f` | `<leader>pf` | find a file in the project (git repo) |
| `C-c p s` | `<leader>ps` | search the project |
| `C-c p w` | `<leader>pws` | search for the word under the cursor |
| `C-c p b` | `<leader>pb` | switch buffer |
| `C-c p v` | `<leader>pv` | file explorer |
| `C-c g s` | `<leader>gs` | git status |
| `C-c s` | `<leader>s` | replace the word under the cursor |
| `C-c d` | | duplicate the line |
| `M-p`, `M-n` | `K`, `J` (visual) | move the line up, down |

Copy and paste share the macOS clipboard.

## Terminal

| Keys | Action |
| --- | --- |
| `C-c t` | show the project's terminal, press again inside it to hide it |
| `C-c C-t` in the terminal | copy mode: move and select as usual, same keys to leave |

Typing `exit` closes it. It needs `cmake` and `libtool`, which build vterm the first time.

## macOS

If `C-SPC` does nothing, turn off System Settings, Keyboard, Keyboard Shortcuts, Input Sources, "Select the previous input source".

Use left Option for Meta. rifo takes only `M-RET` first: use Command for that. With Command, macOS, rifo or pobu takes `M-TAB`, `M-h`, `M-l`, `M-SPC`, `` M-` ``, `M-m`, `M-?`, `M-#`, `M-$` and `M-%`: use Option for those.

## What this config adds

Learn these after the keys above.

| Keys | Action |
| --- | --- |
| `C-x d` | file manager (dired). `RET` opens, `q` leaves |
| `C-x C-g` | open the file or URL under the cursor |
| `C-c i m` | jump to a function or heading |
| `C-c m s` | git status (Magit). `?` shows its keys, `q` leaves |
| `C-c m l` | git log |
| `C-c h f` | find files by name |
| `C-c h r` | recent files |
| `C-c h g g` | search a git repo |
| `F5` | compile, or repeat the last compile |
| `F6` | compile with a new command |
| `C-c M-q` | join a paragraph into one line |
| `C-x p d` | insert a timestamp |
| `C-x p s` | search files for the selected text |

In Magit, `s` stages, `c c` commits and `P p` pushes.

### Keys your terminal may not send

Terminals often cannot send these combinations. If one does nothing, press `M-x`, type the command name and press `RET`.

| Keys | Command | Action |
| --- | --- | --- |
| `C-,` | `rc/duplicate-line` | duplicate the line |
| `C->` | `mc/mark-next-like-this` | add a cursor at the next match |
| `C-<` | `mc/mark-previous-like-this` | add a cursor at the previous match |
| `C-c C-<` | `mc/mark-all-like-this` | add a cursor at every match |
| `C-S-c C-S-c` | `mc/edit-lines` | add a cursor on each selected line |

## Org mode

Notes and to-do lists in `.org` files. Agenda and capture need this once:

```sh
mkdir -p ~/Documents/Agenda && touch ~/Documents/Agenda/Tasks.org
```

| Keys | Action |
| --- | --- |
| `TAB` | fold or unfold a heading |
| `C-c C-t` | cycle TODO state |
| `C-c c` | capture a task |
| `C-x a` | agenda |

## Linked notes (org-roam)

Small Org notes that link to each other, kept in `~/Documents/Notes`.

| Keys | Action |
| --- | --- |
| `C-c n n` | open a note, or type a new title to make one |
| `C-c n i` | link to a note, making it if needed |
| `C-c n b` | show or hide the notes that link to this one |
| `C-c n g` | graph of all notes, in the browser |

`C-c C-c` saves a new note. `RET` picks the highlighted match; `C-j` uses exactly what you typed.
The list of links lives in `~/.emacs.d/org-roam.db`. Do not sync that file: every device rebuilds its own.

## Things that may surprise you

- No backup files are made. Save often and use git.
- Trailing spaces are deleted on save in most code files.
- C, C++, Rust, Go and Python files are formatted on save. `M-x rc/toggle-format-on-save` turns it off until Emacs closes.
- `TAB` adds space at the cursor, or moves the selected lines right. `S-TAB` moves them left. `C-M-\` lines up the selected code.
- Brackets in Lisp files stay balanced (paredit), so deleting one can seem blocked.
- Completion suggestions pop up as you type (company). `RET` accepts.
- Type a snippet key and press `TAB` to expand it. Snippets are in `emacs/.emacs.d/snippets`.
- TypeScript features need Node.js installed.

## Changing the config

| Path in `emacs/.emacs.d` | Content |
| --- | --- |
| `early-init.el` | startup speed: memory, first window, package loading |
| `init.el` | theme, packages, most keys |
| `rc/rc.el` | package install helpers |
| `rc/misc-rc.el` | general settings and small commands |
| `rc/org-mode-rc.el` | Org settings |
| `rc/format-rc.el` | formatting on save, and the style for C |
| `rc/terminal-rc.el` | terminal inside Emacs |
| `rc/keys-rc.el` | Neovim-style keys, clipboard |
| `rc/macos-rc.el` | Meta keys and `PATH` in the app |
| `custom.el` | settings Emacs saves itself |
| `local/` | C/C++ mode and tatr (task notes), not installed from MELPA |

- Languages set up: TypeScript, Svelte, Go, Rust, C, C++, Java, Kotlin, C#, Swift, Typst and Lua, plus
  common config formats. HTML, CSS, JavaScript and Python use the modes built into Emacs.
- Add a package: `(rc/require 'package-name)` in `init.el`. It installs on the next start.
- Add a key: `(global-set-key (kbd "C-c d") 'rc/duplicate-line)`.
- Change the theme: edit the `rc/require-theme` line.
- Apply changes: restart Emacs.
- Config broken: run `emacs -q` to start without it, or `emacs --debug-init` to see the error.
