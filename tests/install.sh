#!/bin/sh
# Tests for `hrules install`, in plain sh, against throwaway repositories.
#
#   sh tests/install.sh
#   TEST_SH=dash dash tests/install.sh
#
# The second line runs everything under dash too. On macOS, sh is bash in
# disguise and accepts bash-only syntax that a strict POSIX shell rejects.

set -eu

repo_root=$(cd "$(dirname "$0")/.." && pwd -P)
sh_cmd=${TEST_SH:-sh}

# Everything happens in a temporary folder, removed however the tests end.
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# The tests run the script being written against a clone of the kit, so the
# kit's state, committed or not, is whatever a test makes it.
kit="$work/kit"
git clone -q "$repo_root" "$kit"
mkdir -p "$kit/bin"
cp "$repo_root/bin/hrules" "$kit/bin/hrules"
hrules="$kit/bin/hrules"

failures=0
pass() { printf 'ok   %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1"; failures=$((failures + 1)); }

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

# Every file's checksum, so a test can tell whether anything changed.
snapshot() {
  (cd "$1" && find . -path ./.git -prune -o -type f -exec cksum {} + | sort)
}

# A refusal fails, says why in one line, and changes nothing.
expect_refusal() {
  name=$1 dir=$2 why=$3
  before=$(snapshot "$dir")
  if out=$("$sh_cmd" "$hrules" install "$dir" 2>&1); then
    fail "$name: the install went ahead"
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

# --- Refusals ---------------------------------------------------------------

mkdir "$work/plain"
expect_refusal "refuses a folder outside git" "$work/plain" "not in a git repository"

dir=$(new_repo sub-repo)
mkdir "$dir/sub"
expect_refusal "refuses a subfolder" "$dir/sub" "is a subfolder"

dir=$(new_repo dirty)
printf 'changed\n' >> "$dir/README.md"
expect_refusal "refuses uncommitted changes" "$dir" "uncommitted changes"

dir=$(new_repo has-kit)
mkdir "$dir/house-rules"
printf 'old\n' > "$dir/house-rules/README.md"
git -C "$dir" add house-rules
git_test -C "$dir" commit -q -m "add an old kit"
expect_refusal "refuses an existing kit" "$dir" "already has house-rules"

if out=$("$sh_cmd" "$hrules" install "$work/missing" 2>&1); then
  fail "refuses a missing folder: the install went ahead"
elif [ -e "$work/missing" ]; then
  fail "refuses a missing folder: the folder was created"
else
  case $out in
    *"is not a folder"*) pass "refuses a missing folder" ;;
    *) fail "refuses a missing folder: said '$out'" ;;
  esac
fi

if "$sh_cmd" "$hrules" >/dev/null 2>&1; then
  fail "shows usage without a command: it went ahead"
else
  pass "shows usage without a command"
fi

# ---------------------------------------------------------------------------

if [ "$failures" -ne 0 ]; then
  echo "$failures failed"
  exit 1
fi
echo "all passed"
