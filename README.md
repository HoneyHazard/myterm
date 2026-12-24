# myterm

Open any command in a terminal window, in whichever terminal emulator actually
works on this machine.

```sh
myterm                          # a shell
myterm 'make && ./run'          # a shell command line
myterm -t "Build" -- make -j8   # exact arguments, with a title
myterm --xfce htop              # in a particular terminal
myterm --wait ./job.sh          # wait, and return its exit status
myterm --attach work            # open or create a tmux session
```

Use it in key bindings and scripts instead of naming a terminal. When you
change terminals, or move to a machine that has a different one, nothing else
needs editing.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/HoneyHazard/myterm/main/install.sh | bash
```

This puts one bash script in `~/.local/bin`. It needs bash 4.4 or newer and the
usual Linux command-line tools. To remove it, add ` -s -- --uninstall` after
`bash`. If you use
[eget](https://github.com/zyedidia/eget), `eget HoneyHazard/myterm --to ~/.local/bin`
works too; settings are then opened with `myterm --configure`.

## What it does

- **Falls back.** A terminal counts as working only once your command is running
  in its window. If it crashes, hangs or is missing, the next one is tried. Your
  command never runs twice.
- **Tells you.** Problems are shown in the new window for a few seconds and in the
  terminal you called it from.
- **Learns from crashes.** If a GPU terminal crashes, later windows use software
  drawing. A terminal that keeps failing to start is tried last for a day.
- **Survives a broken `~/.bashrc`.** If your startup files end the shell, the command
  runs without them. `myterm --safe` skips them altogether.
- **Cleans the environment.** Variables such as `TMUX` and library paths leaked by Snap
  packages do not reach the new window.

## Settings

`myterm_configure` opens a text interface that works in tmux and over ssh. It can
choose the default terminal, switch GPU or software drawing, set the font size,
open a test window, install other terminals and start the settings tools they
come with. Settings are kept per host, so a synced home directory is fine.

**Settings tools** lists what can configure each terminal: its own tools, web
editors, and independent projects such as ghostty-config, wezterm-tui, ztc and
recol, which it offers to install. `myterm --tools` prints the list;
[docs/TOOLS.md](docs/TOOLS.md) says what was tested and what was left out.

`myterm --doctor` looks for common problems, including slow or broken shell
startup files, and names the slowest lines.

## Backup

```sh
myterm --backup                                   # settings of all terminals
myterm --import FILE                              # restore everything
myterm --import FILE --only-terminals kitty --groups "fonts colors"
```

Current settings are backed up before every import. Importing by group works for
kitty and Ghostty; other terminals are imported whole. Backups contain your
settings files as they are, so check them before sharing.

## Terminals

Ghostty, kitty, WezTerm, Alacritty, foot, Rio, Contour, COSMIC Terminal, Ptyxis,
GNOME Terminal, GNOME Console, Konsole, xfce4-terminal, MATE Terminal, Tilix,
Terminator, LXTerminal, QTerminal, urxvt, st and xterm, or your own command. See
[docs/TERMINALS.md](docs/TERMINALS.md) for what has been tested.

Only Linux is supported. macOS and BSD are not, but forks and patches are welcome.

More: [how it works](docs/ARCHITECTURE.md) · [troubleshooting](docs/TROUBLESHOOTING.md) · MIT licence
