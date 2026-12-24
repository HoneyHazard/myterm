# Terminals

"Tested" means myterm opened a real window with it on Fedora 43 with X11. The
others follow their documentation. If one does not work, myterm falls back; please
open an issue.

| Terminal | Draws with | Status |
|---|---|---|
| Ghostty 1.4, kitty 0.43 | GPU | tested |
| xfce4-terminal, urxvt 9.31, xterm 411 | CPU | tested |
| WezTerm, Alacritty, Rio, Contour, COSMIC Terminal | GPU | not tested |
| foot (Wayland only) | CPU | not tested |
| Ptyxis, GNOME Console | GPU through GTK 4 | not tested |
| GNOME Terminal, Konsole, MATE Terminal, Tilix, Terminator, LXTerminal, QTerminal, st | CPU | not tested |

## Which one?

- **Old or troublesome GPU:** xfce4-terminal. xterm and urxvt start fastest.
- **Wayland, light and quick:** foot.
- **Most features:** kitty, WezTerm or Ghostty.
- **Fast and minimal:** Alacritty. It has no tabs, so it goes well with tmux.
- **Newer projects to watch:** Rio and Contour.

## Option support

| Option | Works in |
|---|---|
| `--class` | Ghostty and kitty (X11 instance name), WezTerm, Alacritty, foot, xfce4-terminal, urxvt, st, xterm |
| `--font-size` | Ghostty, kitty, WezTerm, Alacritty, foot, xfce4-terminal, urxvt, xterm |
| `--software` | GPU terminals |

`--font-size` uses the generic Monospace font in foot, xfce4-terminal, urxvt and xterm.
