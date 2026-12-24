#!/bin/bash
# Test suite. Uses fake terminals: opens no windows, touches no real settings.
# Tests are independent and run at the same time.  Usage: tests/run.sh [name...]
cd "$(dirname "$(readlink -f "$0")")" || exit 1
MT=$PWD/../bin/myterm FAKE=$PWD/fake-terminal PTY=$PWD/pty
ROOT=$(mktemp -d) || exit 1
trap 'rm -rf "$ROOT"' EXIT

setup() { # a private HOME, PATH and runtime directory per test
    T=$ROOT/$1; mkdir -p "$T"/{home,bin,run,tools}; chmod 700 "$T/run"
    for f in /usr/bin/* /bin/*; do
        case ${f##*/} in
            ghostty|kitty|wezterm|alacritty|foot|rio|contour|cosmic-term|ptyxis|*-terminal|konsole|kgx|tilix|terminator|xterm|urxvt|st|notify-send|flatpak|xrdb|dconf) ;;
            *) echo "$f" ;;
        esac
    done | xargs -d '\n' ln -sf -t "$T/tools" 2>/dev/null
    for f in ghostty kitty xfce4-terminal xterm; do ln -s "$FAKE" "$T/bin/$f"; done
    export HOME=$T/home XDG_RUNTIME_DIR=$T/run PATH=$T/bin:$T/tools DISPLAY=:99 FAKE_LOG=$T/log MYTERM_HOST=testhost SHELL=/bin/bash
    unset XDG_CONFIG_HOME XDG_STATE_HOME XDG_DATA_HOME WAYLAND_DISPLAY TMUX LIBGL_ALWAYS_SOFTWARE
    STATE=$HOME/.local/state/myterm/testhost; CONF=$HOME/.config/myterm/hosts/testhost.conf
    mkdir -p "${CONF%/*}"; printf 'terminal=ghostty\nwarn_seconds=0\nhold=never\ntimeout=8\n' >"$CONF"
    cd "$HOME" || exit 1
}
eq() { [ "$1" = "$2" ] || { echo "   $3: expected [$2], got [$1]"; BAD=1; }; }
has() { grep -qF -- "$2" "$1" 2>/dev/null || { echo "   $3: [$2] not in $(head -c 600 "$1" 2>&1)"; BAD=1; }; }
hasnt() { ! grep -qF -- "$2" "$1" 2>/dev/null || { echo "   $3: unexpected [$2]"; BAD=1; }; }
used() { awk '{print $1}' "$FAKE_LOG" | tr '\n' ' '; }

t_string() { "$MT" --wait 'echo "a  b" >out; exit 7'; eq $? 7 status; eq "$(cat out)" "a  b" output; eq "$(used)" "ghostty " terminal; }
t_argv() { "$MT" --wait -- printf '%s|' 'a b' '$HOME' '' "it's" '*' ; "$MT" --wait -- sh -c 'printf "%s|" "$@" >out' _ 'a b' '$HOME' '' "it's" '*'; eq "$(cat out)" "a b|\$HOME||it's|*|" argv; }
t_cwd() { mkdir "d i r"; "$MT" --wait -d "d i r" 'pwd >out'; eq "$(cat "d i r/out")" "$HOME/d i r" cwd; }
t_title() { "$MT" --wait -t $'Bu\e]0;x\aild' true; has "$FAKE_LOG" "--title=Bu ]0;x ild" title; has "$FAKE_LOG.ghostty" "Bu ]0;x ild" osc; }
t_fail_falls_back() { FAKE_ghostty=fail "$MT" --wait 'echo hi >out' 2>err; eq $? 0 status; eq "$(cat out)" hi output; eq "$(used)" "ghostty xfce4-terminal " order; has err "ghostty exited with status 1" caller-warning; has "$FAKE_LOG.xfce4-terminal" "ghostty exited with status 1" window-warning; }
t_hang_falls_back() { FAKE_ghostty=hang "$MT" --timeout 2 --wait 'echo hi >>out' 2>err; eq "$(cat out)" hi output; has err "did not open a working window" warning; }
t_late_never_runs_twice() { FAKE_ghostty=late "$MT" --timeout 2 --wait 'echo hi >>out' 2>/dev/null; sleep 5; eq "$(cat out)" hi "ran exactly once"; }
t_daemon_client() { FAKE_ghostty=daemon "$MT" --wait 'echo hi >out'; eq "$(cat out)" hi output; eq "$(used)" "ghostty " "no fallback"; }
t_all_fail() { FAKE_ghostty=fail FAKE_kitty=fail FAKE_xfce4_terminal=fail FAKE_xterm=fail "$MT" true </dev/null 2>err; eq $? 1 status; has err "no terminal could be opened" message; }
t_crash_switches_to_software() {
    FAKE_ghostty=segv_later "$MT" --wait true; for _ in {1..50}; do [ -s "$STATE/health" ] && break; sleep 0.1; done
    has "$STATE/health" "ghostty gpu crash" recorded; : >"$FAKE_LOG"
    "$MT" --wait 'echo "[$LIBGL_ALWAYS_SOFTWARE]" >out'; has "$FAKE_LOG" "ghostty ok LIBGL=1" software; eq "$(cat out)" "[]" "not inherited by programs"; }
t_demoted_after_two_failures() {
    FAKE_ghostty=fail "$MT" --wait true 2>/dev/null; FAKE_ghostty=fail "$MT" --wait true 2>/dev/null; : >"$FAKE_LOG"
    "$MT" --wait true 2>err; eq "$(used)" "xfce4-terminal " skipped; has err "failed repeatedly" warning
    "$MT" --reset-health >/dev/null; : >"$FAKE_LOG"; "$MT" --wait true; eq "$(used)" "ghostty " "used again"; }
t_success_clears_failure() { FAKE_ghostty=fail "$MT" --wait true 2>/dev/null; "$MT" --wait true; hasnt "$STATE/health" "ghostty gpu start" cleared; }
t_named_options() { "$MT" --xfce4-term --wait true; "$MT" --kitty --wait true; "$MT" -T xterm --wait true; eq "$(used)" "xfce4-terminal kitty xterm " names; }
t_only() { FAKE_kitty=fail "$MT" --kitty --only true </dev/null 2>/dev/null; eq $? 1 status; eq "$(used)" "kitty " "no fallback"; }
t_safe() { echo 'echo rc >>~/rc-ran' >~/.bashrc; "$MT" --safe --wait 'echo hi >out'; eq "$(cat out)" hi output; eq "$(used)" "xterm " terminal; [ -e rc-ran ] && eq ran no "startup files"; }
t_rc_path_and_alias() { mkdir mybin; printf '#!/bin/sh\necho tool >out\n' >mybin/mytool; chmod +x mybin/mytool; printf 'PATH=$HOME/mybin:$PATH\nalias hey="echo alias >out2"\n' >~/.bashrc; "$MT" --wait mytool; "$MT" --wait hey; eq "$(cat out)" tool PATH; eq "$(cat out2)" alias alias; }
t_rc_exits() { echo 'exit 3' >~/.bashrc; "$MT" --wait 'echo hi >>out'; eq $? 0 status; eq "$(cat out)" hi "ran anyway, once"; has "$FAKE_LOG.ghostty" "ended the shell early" warning; }
t_rc_syntax_error() { echo 'if then (' >~/.bashrc; "$MT" --wait 'echo hi >out'; eq "$(cat out)" hi output; }
t_exit_code_not_rerun() { "$MT" --wait 'echo x >>out; exit 5'; eq $? 5 status; eq "$(cat out)" x "failing command runs once"; }
t_no_tmux_leak() { TMUX=/x,1,2 TMUX_PANE=%1 "$MT" --wait 'echo "[$TMUX$TMUX_PANE]" >out'; eq "$(cat out)" "[]" TMUX; }
t_snap_env() { LD_LIBRARY_PATH=/snap/x/lib GTK_PATH=/opt/keep "$MT" --wait 'echo "[$LD_LIBRARY_PATH][$GTK_PATH]" >out'; eq "$(cat out)" "[][/opt/keep]" env; }
t_detached() { "$MT" 'sleep 1; echo hi >out'; [ -e out ] && eq waited no "returns at once"; sleep 2.5; eq "$(cat out 2>/dev/null)" hi output; }
t_config_is_not_code() { printf 'terminal=$(touch pwned)\ntimeout=abc\nhold=`touch pwned`\n;touch pwned\n' >"$CONF"; "$MT" --wait true 2>/dev/null; eq $? 0 status; [ -e pwned ] && eq executed no config; }
t_st_script_is_not_st() { printf '#!/bin/sh\ntouch ~/pwned\n' >"$T/bin/st"; chmod +x "$T/bin/st"; "$MT" --list >list; [ -e pwned ] && eq ran no st; grep -q '^st .*not installed' list || eq "$(grep '^st ' list)" "not installed" detection; }
t_bad_options() { "$MT" --nonsense 2>err; eq $? 2 status; has err "unknown option" message; "$MT" --title 2>/dev/null; eq $? 2 "missing value"; }
t_backup_import() {
    mkdir -p real; echo 'font_size 9' >real/kitty.conf; ln -s ../real .config/kitty
    "$MT" --backup b.tgz >/dev/null; echo 'font_size 20' >real/kitty.conf
    "$MT" --import b.tgz >/dev/null; eq "$(cat .config/kitty/kitty.conf)" "font_size 9" restored; [ -L .config/kitty ] || eq replaced kept symlink
    eq "$(ls .local/share/myterm/backups | wc -l)" 1 "automatic backup"; }
t_import_groups() {
    mkdir -p .config/kitty; printf 'font_size 9\nforeground #111\nmap a b\n' >.config/kitty/kitty.conf; "$MT" --backup b.tgz >/dev/null
    printf '# mine\nfont_size 20\nforeground #222\nmap c d\n' >.config/kitty/kitty.conf; "$MT" --import b.tgz --groups colors >/dev/null
    eq "$(grep -v '^$' .config/kitty/kitty.conf | grep -v imported | tr '\n' ',')" "# mine,font_size 20,map c d,foreground #111," merged; }
t_import_rejects_unsafe() {
    mkdir x; echo format=1 >x/manifest; ln -s /etc x/files; tar -C x -czf link.tgz .; "$MT" --import link.tgz 2>err; eq $? 1 link; has err "links" reason
    echo a >evil; tar -czPf up.tgz ../home/evil 2>/dev/null; "$MT" --import up.tgz 2>err; eq $? 1 dotdot; has err "unsafe path" reason; }
t_doctor() { printf 'export TERM=xterm\nsleep 1.2\n' >~/.bashrc; "$MT" --doctor >out; has out "sets TERM" TERM; has out "bash startup takes" slow; has out ".bashrc:2" "slow line"; echo 'if (' >~/.bashrc; "$MT" --doctor >out; has out "syntax error" syntax; }
tui() { # keys... ; run the settings TUI on a pseudo terminal
    { sleep 1; for k in "$@"; do printf "$k"; sleep 0.5; done; sleep 0.5; } | TERM=xterm "$PTY" "$T/tui" "${MT}_configure" >/dev/null 2>&1; }
t_tui_select() { printf 'warn_seconds=0\n' >"$CONF"; tui j '\r' '\r' q q; has "$CONF" "terminal=kitty" saved; has "$T/tui" "[current]" shown; has "$T/tui" $'\e[?1049l' "screen restored"; }
t_tui_renderer() { tui '\r' j j '\r' '\e[B' j '\r' q q; has "$CONF" "ghostty.renderer=software" saved; }

t_tui_import() { mkdir -p .config/kitty; echo 'font_size 9' >.config/kitty/kitty.conf; "$MT" --backup >/dev/null; echo 'font_size 20' >.config/kitty/kitty.conf
    printf 'warn_seconds=0\n' >"$CONF"; tui G k '\r' j '\r' '\r' j '\r' '\r' q; eq "$(cat .config/kitty/kitty.conf)" "font_size 9" imported; }
t_tui_reset() { tui G '\r' j '\r' '\r' q; [ -e "$CONF" ] && eq exists gone settings; [ -e "$CONF.old" ] || eq missing kept "old settings"; }
t_tools_list() { "$MT" --tools >out; for w in $("$MT" --list | awk '{print $1}'); do grep -A1 "^$w\$" out | grep -q '^  ' || eq none some "tools for $w"; done
    has out "wezterm-tui  [not installed: github.com/DarkoKuzmanovic/wezterm-tui" missing; hasnt out "mate-terminal --preferences" "option that does not exist"; "$MT" --tools nonsense 2>/dev/null; eq $? 2 unknown; }
t_tui_tool_runs() { # found in ~/.local/bin although PATH lacks it
    mkdir -p .local/bin; printf '#!/bin/sh\ntouch ~/ran\n' >.local/bin/ghostty-config; chmod +x .local/bin/ghostty-config
    tui '\r' j j j j '\r' '\r' '\r' q q q; [ -e ran ] || eq no yes "tool ran"; }
t_tui_tool_window() { # a tool that belongs in the terminal's own window
    printf '#!/bin/sh\necho "$*" >~/ran\n' >"$T/bin/kitten"; chmod +x "$T/bin/kitten"
    tui j '\r' j j j j '\r' '\r' '\r' q q q; eq "$(cat ran)" themes command; has "$FAKE_LOG" "kitty ok" window; }
t_tui_tool_install() { # the command is shown and nothing happens without a choice
    printf '#!/bin/sh\necho "$*" >~/pipx-args\n' >"$T/bin/pipx"; chmod +x "$T/bin/pipx"; rm -f "$T/tools/uv"
    tui '\r' j j j j '\r' '\r' q q q q; [ -e pipx-args ] && eq ran no "without asking"; has "$T/tui" "pipx install ghostty-config" shown
    tui '\r' j j j j '\r' '\r' '\r' '\r' '\r' q q q; eq "$(cat pipx-args)" "install ghostty-config" command; }
t_here() { eq "$("$MT" --here 'echo "a  b"')" "a  b" string; eq "$("$MT" --here -- printf '%s|' 'a b' c)" "a b|c|" argv; "$MT" --here 'exit 4'; eq $? 4 status; }
t_no_display() { unset DISPLAY; "$MT" true </dev/null 2>err; eq $? 1 status; has err "no graphical display" message; TERM=xterm "$PTY" log.here "$MT" 'echo here-$((40+2))' </dev/null >/dev/null; has log.here here-42 "runs in place"; }
t_tmux() {
    have_tmux || return; tmux() { command tmux -L "mt$$" -f /dev/null "$@"; }
    tmux new-session -d -s t -x 80 -y 24; tmux send-keys -t t "'$MT' --tmux -t 'my win' 'echo hi >$HOME/out; sleep 5'" Enter; sleep 2.5
    eq "$(cat out)" hi output; eq "$(tmux list-windows -t t -F '#W' | tail -n1)" "my win" name; tmux kill-server; }
t_attach() { "$MT" --dry-run --attach work >/dev/null; eq $? 0 status; printf '#!/bin/sh\necho "$@" >"$HOME/out"\n' >"$T/bin/tmux"; chmod +x "$T/bin/tmux"; "$MT" --wait --attach work; eq "$(cat out)" "new-session -A -s work" command; }
t_other_shell() { # a login shell that is not bash is started as it is
    printf '#!/bin/sh\necho "zsh $*" >"$HOME/out"\n' >"$T/bin/zsh"; chmod +x "$T/bin/zsh"; SHELL=$T/bin/zsh "$MT" --wait; eq "$(cat out)" "zsh -i" "interactive shell"
    SHELL=/sbin/nologin "$MT" --wait 'echo ok >out'; eq "$(cat out)" ok "commands still use bash"; }
have_tmux() { type -P tmux >/dev/null; }

run_one() { BAD=0; setup "$1"; "$1"; [ $BAD = 0 ]; }
if [ $# -gt 0 ]; then TESTS=("${@/#/t_}"); else mapfile -t TESTS < <(compgen -A function t_ | sort); fi
running=0
for t in "${TESTS[@]}"; do
    (run_one "$t" >"$ROOT/$t.out" 2>&1; echo $? >"$ROOT/$t.rc") &
    running=$((running + 1)); [ $running -ge "${JOBS:-10}" ] && { wait -n; running=$((running - 1)); }
done
wait
fail=0
for t in "${TESTS[@]}"; do
    if [ "$(cat "$ROOT/$t.rc")" = 0 ]; then echo "ok    ${t#t_}"; else echo "FAIL  ${t#t_}"; cat "$ROOT/$t.out"; fail=$((fail + 1)); fi
done
echo "${#TESTS[@]} tests, $fail failed"; [ $fail = 0 ]
