# GVim on Linux: Command Reference for Verification Engineers

This guide covers everyday editing through advanced workflows for SystemVerilog, simulation logs, Markdown, and multi-file projects.

**Scope:** Vim/GVim has thousands of commands, options, functions, and plugin-specific commands. This is a practical reference, not an exhaustive listing of every internal command. Use `:help index`, `:help ex-cmd-index`, and `:help option-list` for the complete references available in your installation.

## 1. Command Notation and Modes

GVim is Vim with a graphical interface. Almost all editing commands work identically in terminal Vim.

| Notation | Meaning |
|---|---|
| `:command` | Run an Ex command: press `Esc`, type the command, then press `Enter`. |
| `command` without a leading colon | Usually a Normal-mode command; press `Esc` first. |
| `<C-w>` | Hold Ctrl and press w. |
| `<C-r>` | Hold Ctrl and press r. |
| `<Esc>` | Press Escape. |
| `<CR>` | Press Enter. |
| `<Tab>` | Press Tab. |
| `<Leader>` | Configurable mapping prefix; normally backslash unless changed. |
| `[count]` | Optional repetition count; do not type the brackets. |
| `{motion}` | A movement such as `w`, `$`, or `}`; do not type the braces. |
| `{name}` | Placeholder to replace with your actual value. |

### Modes

| Command | Mode / purpose |
|---|---|
| `<Esc>` | Return to Normal mode from Insert or Visual mode. |
| `i`, `a`, `o` | Enter Insert mode in different ways. |
| `v` | Enter characterwise Visual mode. |
| `V` | Enter linewise Visual mode. |
| `<C-v>` | Enter blockwise Visual mode, unless remapped. |
| `:` | Enter command-line mode. |
| `R` | Enter Replace mode. |
| `:terminal` | Open an embedded terminal, if supported. |
| `<C-\><C-n>` | Leave terminal input mode and enter Terminal-Normal mode. |

**Linux GVim note:** Ctrl-V may be mapped to paste by GUI-oriented configuration. Use `<C-q>` for blockwise selection when available, or inspect the mapping with `:verbose map <C-v>`.

---

## 2. Starting GVim from a Linux Terminal

These commands are entered in your Linux shell.

| Command | Variations / purpose |
|---|---|
| `gvim` | Start GVim without opening a file. |
| `gvim tb_top.sv` | Open one file. |
| `gvim tb_top.sv agent.sv scoreboard.sv` | Open several files in the argument list. |
| `gvim *.sv` | Open shell-matched SystemVerilog files in the current directory. |
| `gvim -p tb_top.sv agent.sv` | Open files in separate tabs. |
| `gvim -o tb_top.sv agent.sv` | Open files in horizontal splits. |
| `gvim -O tb_top.sv agent.sv` | Open files in vertical splits. |
| `gvim -d expected.log actual.log` | Open two files in diff mode. |
| `gvim -R simulation.log` | Open read-only; this is not an absolute protection against forced writes. |
| `gvim -M simulation.log` | Disable modification and writing initially. Options can still be changed later. |
| `gvim +120 tb_top.sv` | Open at line 120. |
| `gvim +/uvm_error simulation.log` | Open at the first matching search result. |
| `gvim '+set number' tb_top.sv` | Execute an Ex command at startup. |
| `gvim -c 'set number' tb_top.sv` | Another startup-command form; `-c` can be repeated. |
| `gvim -S project.vim` | Source a session or command file at startup. |
| `gvim -u NONE -U NONE tb_top.sv` | Start without user vimrc/gvimrc configuration. Useful for debugging. |
| `gvim --clean tb_top.sv` | Start with clean defaults on versions supporting this option. |
| `gvim -f tb_top.sv` | Stay in the foreground instead of detaching. |
| `gvim --version` | Show version and compiled features. |
| `gvim --help` | Show command-line options. |

### Reuse a running GVim instance

These require client-server support and a compatible GUI/display environment.

| Command | Purpose |
|---|---|
| `gvim --servername VERIFY tb_top.sv` | Start an instance with server name `VERIFY`. |
| `gvim --serverlist` | List available server names. |
| `gvim --servername VERIFY --remote agent.sv` | Open a file in that instance. |
| `gvim --servername VERIFY --remote-tab agent.sv` | Open a file in a new tab in that instance. |
| `gvim --servername VERIFY --remote-tab-silent agent.sv` | Similar, but suppress the warning if the server is absent. |
| `gvim --servername VERIFY --remote-send '<Esc>:w<CR>'` | Send keystrokes to the instance. |

---

## 3. Opening, Saving, Reloading, and Exiting

| Command | Variations / purpose |
|---|---|
| `:e filename` | Edit a file. |
| `:edit filename` | Long form of `:e`. |
| `:e` | Re-edit the current file; may refuse if it has unsaved changes. |
| `:e!` | Reload from disk, discarding unsaved changes. |
| `:enew` | Create a new unnamed buffer. |
| `:w` | Save the current buffer. |
| `:write` | Long form of `:w`. |
| `:w filename` | Write a copy to another filename; does not normally rename the current buffer. |
| `:saveas filename` | Save under a new name and make it the current filename. |
| `:w!` | Force writing where possible; does not bypass OS permissions. |
| `:wa` | Save all modified buffers. |
| `:wall` | Long form of `:wa`. |
| `:q` | Close the current window; refuses if unsaved changes would be abandoned. |
| `:q!` | Force close; can discard unsaved changes if the buffer is abandoned. |
| `:qa` | Quit all windows. |
| `:qa!` | Quit everything without saving. |
| `:wq` | Save and close the current window. |
| `:wqa` | Save all buffers and quit. |
| `:x` | Save if modified, then close the current window. |
| `ZZ` | Normal-mode equivalent of `:x`. |
| `ZQ` | Normal-mode equivalent of `:q!`. |
| `:checktime` | Check whether files were changed externally. |
| `:set autoread` | Allow unchanged buffers to reload when external changes are detected. |
| `:set readonly` | Mark the current buffer read-only. |
| `:set noreadonly` | Remove the read-only flag. |
| `:setlocal nomodifiable` | Prevent edits to the current buffer. |
| `:setlocal modifiable` | Allow edits again. |

**Warning:** Commands containing `!` can discard work or override safeguards. Read the command before executing it.

---

## 4. Basic Cursor
