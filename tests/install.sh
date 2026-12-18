#!/bin/sh
# Tests for `hrules install`, in plain sh, against throwaway repositories.
#
#   sh tests/install.sh
#   TEST_SH=dash dash tests/install.sh
#
# The second line runs everything under dash too. On macOS, sh is bash in
# disguise and accepts bash-only syntax that a strict POSIX shell rejects.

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

# Every path, and every readable file's checksum, so a test can tell whether
# anything was added, removed or changed, folders and links included.
snapshot() {
  (
    cd "$1"
    find . -path ./.git -prune -o -print | sort
    find . -path ./.git -prune -o -type f -exec cksum {} + 2>/dev/null | sort
  ) || true
}

# A refusal fails, says why in one line, and changes nothing.
expect_refusal() {
  name=$1 dir=$2 why=$3 script=${4:-$hrules}
  before=$(snapshot "$dir")
  if out=$("$sh_cmd" "$script" install "$dir" 2>&1); then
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

dir=$(new_repo git-folder)
expect_refusal "refuses the .git folder itself" "$dir/.git" "not in a git repository"

dir=$(new_repo case-repo)
if [ -d "$work/CASE-REPO" ]; then
  check "accepts the top folder typed with other capitals, where the filesystem ignores them" \
    '"$sh_cmd" "$hrules" install "$work/CASE-REPO" >/dev/null 2>&1 && [ -d "$dir/house-rules" ]'
fi

dir=$(new_repo untracked)
git -C "$dir" config status.showUntrackedFiles no
printf 'new\n' > "$dir/notes.txt"
expect_refusal "refuses untracked files, whatever git status is set to show" "$dir" "uncommitted changes"

dir=$(new_repo 'back\cslash')
printf 'changed\n' >> "$dir/README.md"
expect_refusal "prints a path with a backslash in full" "$dir" 'back\cslash has uncommitted changes'

for pattern in 'house-rules/' '*.md'; do
  dir=$(new_repo "ignores-$(printf '%s' "$pattern" | tr -c 'a-z' '-')")
  printf '%s\n' "$pattern" > "$dir/.gitignore"
  git -C "$dir" add .gitignore
  git_test -C "$dir" commit -q -m "ignore $pattern"
  expect_refusal "refuses when .gitignore would hide kit files ($pattern)" "$dir" "(ignored by .gitignore:1:$pattern)"
done

dir=$(new_repo ignores-version)
printf 'VERSION\n' > "$dir/.gitignore"
git -C "$dir" add .gitignore
git_test -C "$dir" commit -q -m "ignore VERSION"
expect_refusal "refuses when only VERSION would be ignored, naming that one file" "$dir" "git would ignore the kit file house-rules/VERSION (ignored by .gitignore:1:VERSION)"

dir=$(new_repo reincludes-kit)
printf '*.md\n!house-rules/**\n' > "$dir/.gitignore"
git -C "$dir" add .gitignore
git_test -C "$dir" commit -q -m "ignore *.md except the kit"
check "installs when a rule re-includes the kit" \
  '"$sh_cmd" "$hrules" install "$dir" >/dev/null 2>&1 && [ -f "$dir/house-rules/README.md" ]'

dir=$(new_repo excludes-kit)
printf 'house-rules/\n' >> "$dir/.git/info/exclude"
expect_refusal "names the ignore rule wherever it lives" "$dir" "(ignored by .git/info/exclude:"

dir=$(new_repo dangling-link)
ln -s missing "$dir/house-rules"
git -C "$dir" add house-rules
git_test -C "$dir" commit -q -m "add a dangling link"
expect_refusal "refuses when git can't check its ignore rules, giving git's reason" "$dir" "beyond a symbolic link"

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

# An apostrophe in the kit's path tests the quoting of the printed command.
side_kit=$(kit_clone "side kit's clone")
git -C "$side_kit" checkout -q -b side
dir=$(new_repo kit-on-side)
expect_refusal "refuses while the kit clone isn't on main" "$dir" "is on side, not main" "$side_kit/bin/hrules"
switch=$(printf '%s\n' "$out" | sed -n 's/.*(switch with: \(.*\))$/\1/p')
check "prints a switch command that works, whatever the kit's path" \
  'eval "$switch" >/dev/null 2>&1 && [ "$(git -C "$side_kit" symbolic-ref --short HEAD)" = main ]'

detached_kit=$(kit_clone detached-kit)
git -C "$detached_kit" checkout -q --detach
dir=$(new_repo kit-detached)
expect_refusal "refuses while the kit clone is on no branch" "$dir" "is on no branch, not main" "$detached_kit/bin/hrules"

mkdir "$work/linked-bin"
ln -s "$hrules" "$work/linked-bin/hrules"
dir=$(new_repo through-link)
expect_refusal "refuses to run through a link" "$dir" "is a link; put the kit's bin/ folder on PATH" "$work/linked-bin/hrules"

ln -s "$kit/bin" "$work/linked-folder"
dir=$(new_repo through-linked-folder)
check "finds the kit through a linked bin/ folder" \
  '"$sh_cmd" "$work/linked-folder/hrules" install "$dir" >/dev/null 2>&1 && [ -d "$dir/house-rules" ]'

mkdir -p "$work/loose/bin"
cp "$hrules" "$work/loose/bin/hrules"
dir=$(new_repo loose-target)
expect_refusal "refuses when the folder above it isn't a kit clone" "$dir" "isn't a house-rules clone" "$work/loose/bin/hrules"

new_repo cdpath-here/t >/dev/null
new_repo cdpath-elsewhere/t >/dev/null
(cd "$work/cdpath-here" && CDPATH="$work/cdpath-elsewhere" "$sh_cmd" "$hrules" install t >/dev/null 2>&1) || true
check "installs into the folder named, whatever CDPATH says" \
  '[ -d "$work/cdpath-here/t/house-rules" ] && [ ! -e "$work/cdpath-elsewhere/t/house-rules" ]'

adopted=$(new_repo adopted)
mkdir -p "$adopted/bin" "$adopted/house-rules"
cp "$hrules" "$adopted/bin/hrules"
printf '# Kit\n' > "$adopted/house-rules/README.md"
printf 'abc1234\n' > "$adopted/house-rules/VERSION"
git -C "$adopted" add bin house-rules
git_test -C "$adopted" commit -q -m "adopt the kit"
dir=$(new_repo from-adopted)
expect_refusal "refuses to install from a repository that adopted the kit" "$dir" "adopted house-rules" "$adopted/bin/hrules"

check "shows usage without a command" '! "$sh_cmd" "$hrules" >/dev/null 2>&1'

# --- Copying the kit ---------------------------------------------------------

dir=$(new_repo default-path)
(cd "$dir" && "$sh_cmd" "$hrules" install >/dev/null 2>&1) || true
check "installs into the current folder when no path is given" '[ -d "$dir/house-rules" ]'

dir=$(new_repo clean)
head_before=$(git -C "$dir" rev-parse HEAD)
check "installs into a clean repository" '"$sh_cmd" "$hrules" install "$dir" >/dev/null 2>&1'

expected=$(git -C "$kit" ls-tree -r --name-only HEAD house-rules | grep -v '^house-rules/custom/' | sort)
copied=$(cd "$dir" && find house-rules -type f ! -name VERSION | sort)
check "copies every committed kit file, and nothing else" '[ "$copied" = "$expected" ]'
check "leaves custom/ behind" '[ ! -e "$dir/house-rules/custom" ]'
check "writes VERSION from git describe" \
  '[ "$(cat "$dir/house-rules/VERSION")" = "$(git -C "$kit" describe --tags --always)" ]'
check "leaves no temporary folder behind" \
  '[ -z "$(cd "$dir" && find . -maxdepth 1 -name ".house-rules.*")" ]'
check "commits nothing" '[ "$(git -C "$dir" rev-parse HEAD)" = "$head_before" ]'

dirty_kit=$(kit_clone dirty-kit)
printf 'UNCOMMITTED-EDIT\n' >> "$dirty_kit/house-rules/README.md"
dir=$(new_repo from-dirty-kit)
if ! "$sh_cmd" "$dirty_kit/bin/hrules" install "$dir" >/dev/null 2>&1; then
  fail "installs from a clone with uncommitted edits"
elif [ ! -f "$dir/house-rules/README.md" ]; then
  fail "installs from a clone with uncommitted edits: no kit copied"
elif grep -q UNCOMMITTED-EDIT "$dir/house-rules/README.md"; then
  fail "copies the committed kit, not uncommitted edits in its clone"
else
  pass "copies the committed kit, not uncommitted edits in its clone"
fi

# --- Leaving the root alone -----------------------------------------------------

# The install only adds house-rules/. The repository's own instruction files
# are adopt-kit's to change, on its own branch.
dir=$(new_repo has-instructions)
printf '# Claude\n' > "$dir/CLAUDE.md"
printf '# Agents\n' > "$dir/AGENTS.md"
git -C "$dir" add CLAUDE.md AGENTS.md
git_test -C "$dir" commit -q -m "add both"
"$sh_cmd" "$hrules" install "$dir" >/dev/null 2>&1 || true
check "changes nothing outside house-rules/" \
  '[ "$(git -C "$dir" status --porcelain --untracked-files=normal)" = "?? house-rules/" ] && [ "$(cat "$dir/CLAUDE.md")" = "# Claude" ] && [ "$(cat "$dir/AGENTS.md")" = "# Agents" ]'

dir=$(new_repo no-instructions)
"$sh_cmd" "$hrules" install "$dir" >/dev/null 2>&1 || true
check "creates no instruction file" '[ ! -e "$dir/AGENTS.md" ] && [ ! -e "$dir/CLAUDE.md" ]'

# --- Reporting, and running twice ------------------------------------------------

dir=$(new_repo report)
out=$("$sh_cmd" "$hrules" install "$dir" 2>&1) || true
check "reports that only house-rules/ changed, and how to undo it" \
  'has "$out" "Nothing outside house-rules/ changed" && has "$out" "delete that folder"'
check "gives the sentence that starts adoption" \
  'has "$out" "say: Read house-rules/README.md and gather your bearings"'

expect_refusal "changes nothing on a second run" "$dir" "already has house-rules"

# --- Permissions ----------------------------------------------------------------

if [ "$(id -u)" -ne 0 ]; then
  dir=$(new_repo read-only)
  chmod 555 "$dir"
  expect_refusal "refuses a repository it can't write to" "$dir" "can't be written to"
  chmod 755 "$dir"
fi

# --- Cleaning up after a failure or an interrupt ---------------------------------

# A tar that fails once the staging folder exists, and one that is slow enough
# to be interrupted.
mkdir "$work/failing-tar" "$work/slow-tar"
printf '#!/bin/sh\nexit 1\n' > "$work/failing-tar/tar"
printf '#!/bin/sh\nsleep 2\nexit 1\n' > "$work/slow-tar/tar"
chmod +x "$work/failing-tar/tar" "$work/slow-tar/tar"

left_behind() {
  (cd "$1" && find . -maxdepth 1 \( -name '.house-rules.*' -o -name house-rules \))
}

dir=$(new_repo failing-step)
if PATH="$work/failing-tar:$PATH" "$sh_cmd" "$hrules" install "$dir" >/dev/null 2>&1; then
  fail "cleans up when a step fails: the install went ahead"
elif [ -n "$(left_behind "$dir")" ]; then
  fail "cleans up when a step fails: left $(left_behind "$dir")"
else
  pass "cleans up when a step fails"
fi

dir=$(new_repo interrupted)
PATH="$work/slow-tar:$PATH" "$sh_cmd" "$hrules" install "$dir" >/dev/null 2>&1 &
pid=$!
# Wait until the staging folder exists, so the signal lands mid-install and
# not before it starts, however fast or slow the machine is.
tries=0
while [ -z "$(cd "$dir" && find . -maxdepth 1 -name '.house-rules.*')" ] && [ "$tries" -lt 50 ]; do
  sleep 0.1
  tries=$((tries + 1))
done
started=$(cd "$dir" && find . -maxdepth 1 -name '.house-rules.*')
kill -TERM "$pid" 2>/dev/null || true
wait "$pid" 2>/dev/null || true
check "cleans up when interrupted mid-install" '[ -n "$started" ] && [ -z "$(left_behind "$dir")" ]'

# --- One pointer block --------------------------------------------------------------

# adopt-kit adds the pointer, and the kit's own AGENTS.md carries one. The two
# copies must match, or they drift apart.
block() { sed -n '/<!-- house-rules:start -->/,/<!-- house-rules:end -->/p' "$1"; }
in_skill=$(block "$kit/house-rules/skills/adopt-kit/SKILL.md" | sed 's/^  //')
in_kit=$(block "$kit/AGENTS.md")
check "keeps adopt-kit's pointer block the same as the kit's own AGENTS.md" \
  '[ -n "$in_skill" ] && [ "$in_skill" = "$in_kit" ]'

# ---------------------------------------------------------------------------

if [ "$failures" -ne 0 ]; then
  echo "$failures failed"
  exit 1
fi
echo "all passed"
