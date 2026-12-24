# Settings tools

What `myterm --tools` and *Settings tools* in `myterm_configure` offer, from a search
of GitHub in December 2026. "Tested" means installed with the command myterm shows
and started, on Fedora 43. These are independent projects: myterm does not check
their code, and several are young. `myterm --backup` first is a good habit.

## Offered

| Tool | For | What it is | Tested |
|---|---|---|---|
| [ghostty-config](https://github.com/Vitruves/ghostty-config) | Ghostty | text interface: all settings, themes, fonts | yes |
| [SpookiUI](https://github.com/mattj85/SpookiUI) | Ghostty | text interface: all settings, applied live | yes |
| [ghostcfg](https://github.com/samkleespies/ghostcfg) | Ghostty | text interface: settings in tabs, themes | yes |
| [ghostty.zerebos.com](https://github.com/zerebos/ghostty-config) | Ghostty | web page, gives you the file | page loads |
| [ztc](https://github.com/wadevelopers/ztc) | kitty, Alacritty | text interface: colours and eight settings | yes |
| [PBKittyConfigStudio](https://github.com/ppoilbarbe/PBKittyConfigStudio) | kitty | desktop program: all settings | command line only |
| [confitty.app](https://github.com/xyunibuu/Confitty) | kitty | web page, gives you the file | page loads |
| [wezterm-tui](https://github.com/DarkoKuzmanovic/wezterm-tui) | WezTerm | text interface: 42 settings, colours, keys | yes, see below |
| [wez-kv](https://github.com/sorafujitani/wez-kv) | WezTerm | search key bindings (read only) | yes |
| [alacritty-theme-switch](https://github.com/tichopad/alacritty-theme-switch) | Alacritty | theme picker | themes downloaded |
| [recol](https://github.com/nlkli/recol) | Ghostty, kitty, WezTerm, Alacritty | 888 themes with preview | yes, all four |
| [Gogh](https://github.com/Gogh-Co/Gogh) | many | 360 themes | Alacritty, foot |
| [theme.sh](https://github.com/lemnos/theme.sh) | xterm, urxvt, st, foot, Contour | recolours the open window only | installed |
| [terminator-themes](https://github.com/EliverLara/terminator-themes) | Terminator | plugin with a theme browser | downloaded |

- **wezterm-tui** is archived by its author but works. It writes its own `settings.lua`
  and does not take over what `wezterm.lua` already sets. WezTerm uses it after you
  add this above `return config`:
  `for k, v in pairs(require('settings')) do config[k] = v end`
- **recol** writes colours into the settings file itself and may drop comments in
  `alacritty.toml`.
- **Gogh** in xfce4-terminal 1.1 or newer only adds a preset; choose it in Preferences.

## Left out

| Tool | Why |
|---|---|
| [wezterm-settings-ui](https://github.com/jms830/wezterm-settings-ui) | does not build without GTK development files; no licence |
| [set-ur-kitty](https://github.com/DaveAbroo/set-ur-kitty) | finds kitty on Arch Linux only |
| [kitty_config](https://github.com/ershov/kitty_config) | prints the settings, does not change them |
| [kitty_config_gui](https://github.com/Freedomwithin/kitty_config_gui) | no licence |
| [rio-settings](https://github.com/niklasfp/terminal-settings) (desktop) | needs glibc 2.43; the web version is offered |
| [althemer](https://github.com/xdagiz/althemer) | does not build without OpenSSL development files |
| [alacritty-colors](https://github.com/Vitruves/alacritty-colors) | needs Go; not tested |
| [alacritty-themes](https://github.com/rajasegar/alacritty-themes) | writes outdated syntax and drops comments |
| [foot-preview](https://github.com/conig/foot-preview) | no licence |
| [preview-foot-themes](https://github.com/trinitronx/preview-foot-themes) | shows themes, does not set them |
| Gogh for WezTerm | recolours only the open window |

No independent tool was found for Contour, COSMIC Terminal, GNOME Console, LXTerminal
or QTerminal. They have their own settings windows.
