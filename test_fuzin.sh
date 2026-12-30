#!/bin/bash

set -u

root=$(cd "$(dirname "$0")" && pwd)
source "$root/fuzin"

fail() {
    echo "FAIL: $1" >&2
    exit 1
}

"$root/fuzin" --help | grep -q '^Usage:' || fail "--help"

ParseArguments --remove --yay
[[ "$mode:$forceManager" == "remove:yay" ]] || fail "combined arguments"
yay() { :; }
DetectPM
[[ "$packageManager:${operation[*]}" == "yay:yay -Rns" ]] || fail "forced removal manager"

packageManager="brew"
mode="install"
preview="brew info {}"
operation=(brew install)

ListPackages() { printf 'alpha\n'; }
brew() { :; }
marker=$(mktemp "${TMPDIR:-/tmp}/fuzin-marker.XXXXXX") || exit 1
rm -f "$marker"
trap 'rm -f "$marker"' EXIT
fzf() { cat >/dev/null; printf 'al\nalpha; touch %s\n' "$marker"; }
Run >/dev/null || fail "safe package execution"
[[ ! -e "$marker" ]] || fail "selected package was evaluated as code"

ListPackages() { return 42; }
Run >/dev/null 2>&1 && fail "package-list failure was ignored"

ListPackages() { printf 'alpha\n'; }
fzf() { cat >/dev/null; return 130; }
Run >/dev/null 2>&1
[[ $? -eq 130 ]] || fail "fzf cancellation status"

ParseArguments --tap nikitabobko/tap -t foo/bar
[[ "${taps[*]}" == "nikitabobko/tap foo/bar" ]] || fail "--tap parsing"
( ParseArguments --tap ) >/dev/null 2>&1 && fail "--tap without a value was accepted"

tapped=""
brew() { [[ "$1" == "tap" ]] && tapped+="$2 "; }
packageManager="brew"
AddTaps
[[ "$tapped" == "nikitabobko/tap foo/bar " ]] || fail "taps were not added"
packageManager="apt"
( AddTaps ) >/dev/null 2>&1 && fail "--tap was accepted outside Homebrew"
taps=()

IsFullTapName nikitabobko/tap/aerospace || fail "full tap name not recognised"
IsFullTapName aerospace && fail "plain name treated as a tap name"
IsFullTapName "a/b/c d" && fail "name with spaces treated as a tap name"

packageManager="brew"
mode="install"
operation=(brew install)
installed=""
brew() { [[ "$1" == "install" ]] && installed="$2"; }
ListPackages() { printf 'alpha\n'; }
fzf() { cat >/dev/null; printf 'nikitabobko/tap/aerospace\n'; return 1; }
Run >/dev/null <<<"y" || fail "tap-name fallback failed"
[[ "$installed" == "nikitabobko/tap/aerospace" ]] || fail "tap-name fallback did not install"
installed=""
Run >/dev/null <<<"n"
[[ -z "$installed" ]] || fail "tap-name fallback installed without consent"

packageManager="apt"
mode="remove"
source "$root/fuzin"
dpkg-query() { printf 'ii  alpha\nrc  beta\nhi  gamma\n'; }
[[ "$(ListPackages)" == $'alpha\ngamma' ]] || fail "apt remove lists packages that are not installed"

packageManager="dnf"
rpm() { [[ "$*" == *'%{NAME}.%{ARCH}'* ]] && printf 'libfoo.x86_64\nlibfoo.i686\n'; }
[[ "$(ListPackages)" == $'libfoo.i686\nlibfoo.x86_64' ]] || fail "dnf remove merges architectures"
mode="install"
dnf() { [[ "$*" == *'%{name}.%{arch}'* ]] && printf 'libfoo.x86_64\nlibfoo.i686\n'; }
[[ "$(ListPackages)" == $'libfoo.i686\nlibfoo.x86_64' ]] || fail "dnf install merges architectures"

packageManager="pacman"
mode="install"
ListPackages() { printf 'alpha\n'; }
yay() {
    case "$1" in
    -S) installed="$2" ;;
    -Slq) printf 'foo-bin\n' ;;
    esac
}
fzf() {
    cat >/dev/null
    if [[ "$*" == *"AUR>"* ]]; then
        printf '%s\n' "$@" >"$marker"
        printf 'foo-bin\n'
    else
        printf 'foo\n'
        return 1
    fi
}
installed=""
Run >/dev/null <<<"y" || fail "AUR search failed"
[[ "$installed" == "foo-bin" ]] || fail "AUR package was not installed"
grep -qx -- '--query=foo' "$marker" || fail "AUR search lost the typed query"
grep -qx -- '--no-print-query' "$marker" || fail "AUR search can install the typed query"
grep -qx -- '--preview=yay -Si {}' "$marker" || fail "AUR search has no preview"

tmp=$(mktemp -d "${TMPDIR:-/tmp}/fuzin-test.XXXXXX") || exit 1
trap 'rm -rf "$marker" "$tmp"' EXIT
TMPDIR="$tmp" bash -c '
    source "$1"
    DetectPM() { packageManager="brew"; preview=""; }
    CheckFzf() { :; }
    ListPackages() { [[ -n "$(ls "$TMPDIR")" ]] || exit 9; kill -INT $$; sleep 1; }
    main
' _ "$root/fuzin" >/dev/null 2>&1
[[ $? -eq 130 ]] || fail "interrupt test did not end with Ctrl-C while the temp file existed"
[[ -z "$(ls "$tmp")" ]] || fail "Ctrl-C left a temp file behind"

echo "ok"
