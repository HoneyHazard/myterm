#!/usr/bin/env bash
# myterm installer:  curl -fsSL https://raw.githubusercontent.com/HoneyHazard/myterm/main/install.sh | bash
# Options (after "bash -s --"):  --uninstall   --dir DIR (default ~/.local/bin)
# Installs one file and two links. No root, no changes to your shell files.
set -euo pipefail

main() {
    local dir=${MYTERM_BIN:-$HOME/.local/bin} uninstall=0 url line
    url=${MYTERM_URL:-https://github.com/HoneyHazard/myterm/releases/latest/download/myterm}
    while [ $# -gt 0 ]; do
        case $1 in
            --uninstall) uninstall=1 ;;
            --dir) dir=${2:?--dir needs a directory}; shift ;;
            *) echo "unknown option: $1" >&2; exit 2 ;;
        esac
        shift
    done
    if [ $uninstall = 1 ]; then
        rm -f -- "$dir/myterm" "$dir/myterm_configure" "$dir/myterm_config"
        echo "Removed myterm from $dir. Settings stay in ~/.config/myterm."
        return
    fi
    case $(uname -s) in Linux) ;; *) echo "myterm supports only Linux for now." >&2; exit 1 ;; esac
    mkdir -p -- "$dir"
    tmp=$(mktemp "$dir/.myterm.XXXXXX")
    trap 'rm -f -- "$tmp"' EXIT   # tmp is global: the trap runs after main
    if command -v curl >/dev/null; then curl -fsSL --retry 2 -o "$tmp" "$url"
    elif command -v wget >/dev/null; then wget -qO "$tmp" "$url"
    else echo "curl or wget is needed" >&2; exit 1; fi
    # Never replace a working copy with a truncated download or an error page.
    IFS= read -r line <"$tmp" || true
    if [[ $line != '#!'*bash ]] || ! bash -n "$tmp" 2>/dev/null; then
        echo "The download is not a valid myterm; nothing was changed." >&2; exit 1
    fi
    chmod 755 "$tmp"
    "$tmp" --version >/dev/null
    mv -f -- "$tmp" "$dir/myterm"
    ln -sf myterm "$dir/myterm_configure"
    ln -sf myterm "$dir/myterm_config"
    echo "Installed $("$dir/myterm" --version) in $dir"
    case ":$PATH:" in
        *":$dir:"*) echo "Try: myterm htop    Settings: myterm_configure" ;;
        *) echo "Add $dir to your PATH, then try: myterm htop" ;;
    esac
}
main "$@"   # last line on purpose: a partial download runs nothing
