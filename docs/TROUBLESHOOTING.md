# Troubleshooting

Start with `myterm --doctor` and `myterm --log`.

| Problem | Try |
|---|---|
| No window opens from a key binding | `myterm --log`, then `myterm --verbose` in a terminal |
| The wrong terminal opens | `myterm --dry-run` shows the order; `myterm --list` shows which ones are failing |
| A terminal is skipped after you fixed it | `myterm --reset-health` |
| The terminal crashes, or the window stays black | `myterm --software`; make it permanent in `myterm_configure` |
| The shell is slow, or closes at once | `myterm --safe`, then `myterm --doctor` |
| Falls back while the machine is busy | raise the timeout: `--timeout 40`, or Behaviour in `myterm_configure` |
| `unknown terminal type` over ssh | the server lacks your terminal's terminfo entry: `TERM=xterm-256color ssh host` |
| Colours look wrong in tmux | the doctor prints the line for `~/.tmux.conf` |
| A command needs quoting | give separate arguments: `myterm -- prog "a b"` |

A failed command keeps its window open until you press Enter. Use `--hold=never`
to change that once, or Behaviour in `myterm_configure` to change it for good.

On the Linux console, or over ssh without a display, commands run in the current
terminal. `--tmux` opens a new tmux window instead.
