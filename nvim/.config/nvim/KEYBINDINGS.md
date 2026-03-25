# Neovim Keybindings Cheatsheet

> `<leader>` is `Space`

---

## Navigation

### Splits & Panes

| Key     | Action                                          |
| ------- | ----------------------------------------------- |
| `<C-h>` | Move to left split (tmux-aware)                 |
| `<C-l>` | Move to right split (tmux-aware)                |
| `<C-j>` | Move to lower split (tmux-aware)                |
| `<C-k>` | Move to upper split (tmux-aware)                |
| `Zz`    | Toggle zoom current pane (fullscreen / restore) |

### Buffers & Files

| Key                | Action                        |
| ------------------ | ----------------------------- |
| `<Tab>`            | Next buffer                   |
| `<S-Tab>`          | Previous buffer               |
| `<leader>x`        | Close current buffer          |
| `<leader><leader>` | Fuzzy search open buffers     |
| `<leader>s.`       | Recent files                  |
| `<F9>`             | Toggle Neo-tree file explorer |

### In Neo-tree

| Key | Action                        |
| --- | ----------------------------- |
| `v` | Open file in vertical split   |
| `x` | Open file in horizontal split |

---

## Search (Telescope)

| Key          | Action                             |
| ------------ | ---------------------------------- |
| `<leader>sf` | Find files                         |
| `<leader>sg` | Live grep (search text in project) |
| `<leader>sw` | Grep word under cursor             |
| `<leader>s/` | Live grep in open buffers only     |
| `<leader>sH` | Find hidden/gitignored files       |
| `<leader>sr` | Resume last search                 |
| `<leader>/`  | Fuzzy search in current buffer     |
| `<leader>sh` | Search help tags                   |
| `<leader>sk` | Search keymaps                     |
| `<leader>ss` | Search all Telescope pickers       |
| `<leader>sd` | Search diagnostics                 |
| `<leader>sn` | Search Neovim config files         |

---

## LSP

| Key          | Action                         |
| ------------ | ------------------------------ |
| `grd`        | Go to definition               |
| `grD`        | Go to declaration              |
| `grr`        | Find references                |
| `gri`        | Go to implementation           |
| `grt`        | Go to type definition          |
| `grn`        | Rename symbol                  |
| `gra`        | Code action                    |
| `gO`         | Document symbols               |
| `gW`         | Workspace symbols              |
| `<leader>th` | Toggle inlay hints             |
| `<leader>q`  | Open diagnostics quickfix list |

---

## Editing

### General

| Key         | Action                                                      |
| ----------- | ----------------------------------------------------------- |
| `tw`        | Replace word under cursor with yanked text (preserves yank) |
| `<leader>f` | Format buffer                                               |
| `//`        | Clear search highlights                                     |

### Completion (blink.cmp)

| Key                 | Action                            |
| ------------------- | --------------------------------- |
| `<C-n>` / `<C-p>`   | Next / previous suggestion        |
| `<C-y>`             | Accept suggestion                 |
| `<C-e>`             | Dismiss menu                      |
| `<C-space>`         | Open menu / open docs             |
| `<C-k>`             | Toggle signature help             |
| `<Tab>` / `<S-Tab>` | Jump between snippet placeholders |

### Surround (mini.surround)

| Key     | Action                           |
| ------- | -------------------------------- |
| `saiw)` | Surround word with `()`          |
| `sa"`   | Surround selection with `"`      |
| `sd"`   | Delete surrounding `"`           |
| `sr"'`  | Replace surrounding `"` with `'` |

### Text Objects (mini.ai)

| Key   | Action                      |
| ----- | --------------------------- |
| `daf` | Delete around function      |
| `vaf` | Select around function      |
| `dac` | Delete around class         |
| `vac` | Select around class         |
| `va)` | Select around parentheses   |
| `ci'` | Change inside single quotes |

---

## Folding

| Key         | Action                       |
| ----------- | ---------------------------- |
| `za`        | Toggle fold under cursor     |
| `zo`        | Open fold                    |
| `zc`        | Close fold                   |
| `zR`        | Open all folds in file       |
| `zM`        | Close all folds in file      |
| `zj` / `zk` | Jump to next / previous fold |

---

## Git (Gitsigns)

### Navigation

| Key  | Action        |
| ---- | ------------- |
| `]c` | Next hunk     |
| `[c` | Previous hunk |

### Hunk Actions

| Key          | Action                   |
| ------------ | ------------------------ |
| `<leader>hs` | Stage hunk               |
| `<leader>hr` | Reset hunk               |
| `<leader>hS` | Stage entire buffer      |
| `<leader>hR` | Reset entire buffer      |
| `<leader>hu` | Undo stage hunk          |
| `<leader>hp` | Preview hunk inline      |
| `<leader>hb` | Blame current line       |
| `<leader>hd` | Diff against index       |
| `<leader>hD` | Diff against last commit |

### Toggles

| Key          | Action                    |
| ------------ | ------------------------- |
| `<leader>tb` | Toggle inline git blame   |
| `<leader>tD` | Toggle show deleted lines |

---

## Debugger (DAP — Go)

| Key         | Action                     |
| ----------- | -------------------------- |
| `<F4>`      | Start / continue           |
| `<F1>`      | Step into                  |
| `<F2>`      | Step over                  |
| `<F3>`      | Step out                   |
| `<F5>`      | Toggle DAP UI              |
| `<leader>b` | Toggle breakpoint          |
| `<leader>B` | Set conditional breakpoint |

---

## Terminal

| Key          | Action         |
| ------------ | -------------- |
| `<Esc><Esc>` | Close terminal |
