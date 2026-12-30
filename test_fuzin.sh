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

echo "ok"
