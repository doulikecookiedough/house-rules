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

side_kit=$(kit_clone side-kit)
git -C "$side_kit" checkout -q -b side
dir=$(new_repo kit-on-side)
expect_refusal "refuses while the kit clone isn't on main" "$dir" "is on side, not main" "$side_kit/bin/hrules"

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

# --- Pointing the instruction files at the kit --------------------------------

marker='<!-- house-rules:start -->'

dir=$(new_repo no-instructions)
"$sh_cmd" "$hrules" install "$dir" >/dev/null 2>&1 || true
check "creates AGENTS.md with the pointer when there is no instruction file" \
  '[ "$(head -n 1 "$dir/AGENTS.md" 2>/dev/null)" = "$marker" ] && grep -q house-rules/README.md "$dir/AGENTS.md"'

dir=$(new_repo has-claude)
printf '# Rules\n\nBe kind.\n' > "$dir/CLAUDE.md"
git -C "$dir" add CLAUDE.md
git_test -C "$dir" commit -q -m "add CLAUDE.md"
"$sh_cmd" "$hrules" install "$dir" >/dev/null 2>&1 || true
check "puts the pointer at the top of an existing CLAUDE.md, and keeps the rest" \
  '[ "$(head -n 1 "$dir/CLAUDE.md")" = "$marker" ] && [ "$(tail -n 3 "$dir/CLAUDE.md")" = "$(printf "# Rules\n\nBe kind.")" ] && [ ! -e "$dir/AGENTS.md" ]'

dir=$(new_repo has-both)
printf '# Claude\n' > "$dir/CLAUDE.md"
printf '%s\n\n# Agents\n' "$marker" > "$dir/AGENTS.md"
git -C "$dir" add CLAUDE.md AGENTS.md
git_test -C "$dir" commit -q -m "add both"
agents_before=$(cksum < "$dir/AGENTS.md")
"$sh_cmd" "$hrules" install "$dir" >/dev/null 2>&1 || true
check "leaves a file that already has the pointer alone" \
  '[ "$(cksum < "$dir/AGENTS.md")" = "$agents_before" ] && [ "$(head -n 1 "$dir/CLAUDE.md")" = "$marker" ]'

dir=$(new_repo linked)
printf '# Shared\n' > "$dir/CLAUDE.md"
ln -s CLAUDE.md "$dir/AGENTS.md"
git -C "$dir" add CLAUDE.md AGENTS.md
git_test -C "$dir" commit -q -m "link AGENTS.md to CLAUDE.md"
"$sh_cmd" "$hrules" install "$dir" >/dev/null 2>&1 || true
check "keeps a linked instruction file a link, with one pointer" \
  '[ -L "$dir/AGENTS.md" ] && [ "$(grep -c "$marker" "$dir/CLAUDE.md")" = 1 ]'

dir=$(new_repo linked-claude)
printf '# Shared\n' > "$dir/AGENTS.md"
ln -s AGENTS.md "$dir/CLAUDE.md"
git -C "$dir" add CLAUDE.md AGENTS.md
git_test -C "$dir" commit -q -m "link CLAUDE.md to AGENTS.md"
"$sh_cmd" "$hrules" install "$dir" >/dev/null 2>&1 || true
check "keeps a link met first a link, with one pointer in the file it points at" \
  '[ -L "$dir/CLAUDE.md" ] && [ "$(grep -c "$marker" "$dir/AGENTS.md")" = 1 ]'

mode() { ls -l "$1" | cut -c1-10; }

dir=$(new_repo modes-kept)
printf '# Rules\n' > "$dir/CLAUDE.md"
chmod 664 "$dir/CLAUDE.md"
git -C "$dir" add CLAUDE.md
git_test -C "$dir" commit -q -m "add a group-writable CLAUDE.md"
"$sh_cmd" "$hrules" install "$dir" >/dev/null 2>&1 || true
check "keeps an instruction file's permissions" '[ "$(mode "$dir/CLAUDE.md")" = "-rw-rw-r--" ]'

dir=$(new_repo new-agents-mode)
"$sh_cmd" "$hrules" install "$dir" >/dev/null 2>&1 || true
: > "$work/made-normally"
check "gives a new AGENTS.md the permissions any new file gets" \
  '[ "$(mode "$dir/AGENTS.md")" = "$(mode "$work/made-normally")" ]'

dir=$(new_repo ignored-claude)
printf 'CLAUDE.md\n' > "$dir/.gitignore"
git -C "$dir" add .gitignore
git_test -C "$dir" commit -q -m "ignore CLAUDE.md"
printf '# Mine\n' > "$dir/CLAUDE.md"
out=$("$sh_cmd" "$hrules" install "$dir" 2>&1) || true
check "leaves an ignored CLAUDE.md alone, lists it, and creates AGENTS.md" \
  '[ "$(cat "$dir/CLAUDE.md")" = "# Mine" ] && [ "$(head -n 1 "$dir/AGENTS.md" 2>/dev/null)" = "$marker" ] && has "$out" "elsewhere: CLAUDE.md"'

dir=$(new_repo linked-elsewhere)
mkdir "$dir/docs"
printf '# Agents\n' > "$dir/docs/agents.md"
ln -s docs/agents.md "$dir/CLAUDE.md"
git -C "$dir" add docs CLAUDE.md
git_test -C "$dir" commit -q -m "link CLAUDE.md into docs"
out=$("$sh_cmd" "$hrules" install "$dir" 2>&1) || true
check "leaves a link to elsewhere alone, lists it, and creates AGENTS.md" \
  '[ -L "$dir/CLAUDE.md" ] && [ "$(cat "$dir/docs/agents.md")" = "# Agents" ] && [ "$(head -n 1 "$dir/AGENTS.md" 2>/dev/null)" = "$marker" ] && has "$out" "elsewhere: CLAUDE.md"'

dir=$(new_repo agents-linked-elsewhere)
mkdir "$dir/docs"
printf '# Agents\n' > "$dir/docs/agents.md"
ln -s docs/agents.md "$dir/AGENTS.md"
git -C "$dir" add docs AGENTS.md
git_test -C "$dir" commit -q -m "link AGENTS.md into docs"
expect_refusal "refuses when AGENTS.md exists but can't carry the pointer" "$dir" "exists but can't carry the pointer"

# --- Reporting, and running twice ------------------------------------------------

dir=$(new_repo report)
out=$("$sh_cmd" "$hrules" install "$dir" 2>&1) || true
check "reports that nothing is committed, and that adoption commits it" \
  'has "$out" "Nothing is committed" && has "$out" "adopt-kit commits the kit" && has "$out" "gather your bearings"'

expect_refusal "changes nothing on a second run" "$dir" "already has house-rules"

# --- Writing safely -------------------------------------------------------------

# A cat that writes nothing, so writing the pointer comes up short, the way a
# full disk would cut it off.
mkdir "$work/short-cat"
printf '#!/bin/sh\nexit 0\n' > "$work/short-cat/cat"
chmod +x "$work/short-cat/cat"
dir=$(new_repo short-write)
printf '# Rules\n' > "$dir/CLAUDE.md"
git -C "$dir" add CLAUDE.md
git_test -C "$dir" commit -q -m "add CLAUDE.md"
if out=$(PATH="$work/short-cat:$PATH" "$sh_cmd" "$hrules" install "$dir" 2>&1); then
  fail "fails when the pointer can't be written in full"
elif [ "$(cat "$dir/CLAUDE.md")" != "# Rules" ]; then
  fail "fails when the pointer can't be written in full: CLAUDE.md changed"
elif [ -n "$(cd "$dir" && find . -maxdepth 1 -name 'CLAUDE.md.hrules.*')" ]; then
  fail "fails when the pointer can't be written in full: a temporary file was left"
else
  pass "fails when the pointer can't be written in full, leaving the file as it was"
fi
(cd "$dir" && eval "$(printf '%s\n' "$out" | sed -n 's/.*undo it with: //p')") >/dev/null 2>&1 || true
check "gives undo commands that leave the repository as it was" \
  '[ -z "$(git -C "$dir" status --porcelain --untracked-files=normal)" ]'

# A cat that comes up short only for AGENTS.md, so the install fails after
# CLAUDE.md is already changed: the case the undo's `restore` is for. The
# folder's name has an apostrophe, which the printed commands must survive.
real_cat=$(command -v cat)
mkdir "$work/agents-short-cat"
printf '#!/bin/sh\ncase "$1" in *AGENTS.md) exit 0 ;; esac\nexec "%s" "$@"\n' "$real_cat" > "$work/agents-short-cat/cat"
chmod +x "$work/agents-short-cat/cat"
dir=$(new_repo "dou's repo")
printf '# Claude\n' > "$dir/CLAUDE.md"
printf '# Agents\n' > "$dir/AGENTS.md"
git -C "$dir" add CLAUDE.md AGENTS.md
git_test -C "$dir" commit -q -m "add both"
out=$(PATH="$work/agents-short-cat:$PATH" "$sh_cmd" "$hrules" install "$dir" 2>&1) || true
if [ "$(head -n 1 "$dir/CLAUDE.md")" != "$marker" ]; then
  fail "undoes a change already made: the install failed before changing CLAUDE.md"
else
  (cd "$work" && eval "$(printf '%s\n' "$out" | sed -n 's/.*undo it with: //p')") >/dev/null 2>&1 || true
  check "gives undo commands that restore a changed file, in a folder with an apostrophe" \
    '[ -z "$(git -C "$dir" status --porcelain --untracked-files=normal)" ] && [ "$(cat "$dir/CLAUDE.md")" = "# Claude" ]'
fi

if [ "$(id -u)" -ne 0 ]; then
  dir=$(new_repo read-only)
  chmod 555 "$dir"
  expect_refusal "refuses a repository it can't write to" "$dir" "can't be written to"
  chmod 755 "$dir"

  dir=$(new_repo unreadable)
  printf '# Rules\n' > "$dir/CLAUDE.md"
  git -C "$dir" add CLAUDE.md
  git_test -C "$dir" commit -q -m "add CLAUDE.md"
  chmod 200 "$dir/CLAUDE.md"
  expect_refusal "refuses an instruction file it can't read, before writing anything" "$dir" "can't be read and written"
  chmod 600 "$dir/CLAUDE.md"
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

# The block is written in three places: the installer, adopt-kit and the kit's
# own AGENTS.md. Each copy must match, or they drift apart.
block() { sed -n '/<!-- house-rules:start -->/,/<!-- house-rules:end -->/p' "$1"; }
dir=$(new_repo pointer-block)
"$sh_cmd" "$hrules" install "$dir" >/dev/null 2>&1 || true
installed=$(block "$dir/AGENTS.md")
in_skill=$(block "$kit/house-rules/skills/adopt-kit/SKILL.md" | sed 's/^  //')
in_kit=$(block "$kit/AGENTS.md")
check "writes the same pointer block as adopt-kit and the kit's own AGENTS.md" \
  '[ -n "$installed" ] && [ "$installed" = "$in_skill" ] && [ "$installed" = "$in_kit" ]'

# --- After every install above ----------------------------------------------------

check "leaves no temporary file behind" \
  '[ -z "$(cd "$work" && find . -path ./kit -prune -o -name "*.hrules.*" -print)" ]'

# ---------------------------------------------------------------------------

if [ "$failures" -ne 0 ]; then
  echo "$failures failed"
  exit 1
fi
echo "all passed"
