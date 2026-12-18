#!/bin/sh
# Shared setup and helpers for the hrules tests, sourced by each test file
# after it sets cmd to the subcommand it tests.

set -eu

# A CDPATH from the developer's shell could send the `cd` below to a folder of
# the same name elsewhere.
unset CDPATH

# Keep the developer's own git settings out of the tests, such as commit
# signing or a hooks folder, so they give the same result on every machine.
GIT_CONFIG_GLOBAL=/dev/null
GIT_CONFIG_NOSYSTEM=1
export GIT_CONFIG_GLOBAL GIT_CONFIG_NOSYSTEM

repo_root=$(cd "$(dirname "$0")/.." && pwd -P)
sh_cmd=${TEST_SH:-sh}

# Everything happens in a temporary folder, removed however the tests end.
# Its name has a space in it, so every test also checks that paths with
# spaces are quoted.
base=$(mktemp -d)
trap 'chmod -R u+w "$base" 2>/dev/null; rm -rf "$base"' EXIT
work="$base/with space"
mkdir "$work"

# The tests run the script being written against a clone of the kit, so the
# kit's state, committed or not, is whatever a test makes it.
kit="$work/kit"
git clone -q "$repo_root" "$kit"
git -C "$kit" checkout -q -B main
mkdir -p "$kit/bin"
cp "$repo_root/bin/hrules" "$kit/bin/hrules"
hrules="$kit/bin/hrules"

failures=0
pass() { printf 'ok   %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1"; failures=$((failures + 1)); }

# Pass or fail a test on one condition, given in single quotes so its
# variables are read when the test runs: check "what it does" '[ -d "$dir" ]'.
check() {
  if eval "$2"; then pass "$1"; else fail "$1"; fi
}

# Whether some output contains a phrase.
has() {
  case $1 in
    *"$2"*) return 0 ;;
  esac
  return 1
}

git_test() { git -c user.name=test -c user.email=test@example.com "$@"; }

# A repository with one commit and a README.
new_repo() {
  dir="$work/$1"
  mkdir -p "$dir"
  git -C "$dir" init -q -b main
  printf '# %s\n' "$1" > "$dir/README.md"
  git -C "$dir" add README.md
  git_test -C "$dir" commit -q -m "start"
  printf '%s\n' "$dir"
}

# A clone of the test kit on main, with the script being written, for a test
# that needs to change the kit's state without touching the shared one.
kit_clone() {
  clone="$work/$1"
  git clone -q "$kit" "$clone"
  git -C "$clone" checkout -q -B main
  mkdir -p "$clone/bin"
  cp "$hrules" "$clone/bin/hrules"
  printf '%s\n' "$clone"
}

# Every path, every readable file's checksum and every link's target, so a
# test can tell whether anything was added, removed or changed, folders and
# links included.
snapshot() {
  (
    cd "$1"
    find . -path ./.git -prune -o -print | sort
    find . -path ./.git -prune -o -type f -exec cksum {} + 2>/dev/null | sort
    find . -path ./.git -prune -o -type l -print | sort | while IFS= read -r link; do
      printf '%s -> %s\n' "$link" "$(readlink "$link")"
    done
  ) || true
}

# A refusal fails, says why in one line, and changes nothing.
expect_refusal() {
  name=$1 dir=$2 why=$3 script=${4:-$hrules}
  before=$(snapshot "$dir")
  if out=$("$sh_cmd" "$script" "$cmd" "$dir" 2>&1); then
    fail "$name: the $cmd went ahead"
    return 0
  fi
  if [ "$(snapshot "$dir")" != "$before" ]; then
    fail "$name: files changed"
  elif [ "$(printf '%s\n' "$out" | wc -l | tr -d ' ')" != 1 ]; then
    fail "$name: said more than one line"
  else
    case $out in
      *"$why"*) pass "$name" ;;
      *) fail "$name: said '$out'" ;;
    esac
  fi
}

# Report the result, and fail the run if any test failed.
finish() {
  if [ "$failures" -ne 0 ]; then
    echo "$failures failed"
    exit 1
  fi
  echo "all passed"
}
