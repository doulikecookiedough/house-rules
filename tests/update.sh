#!/bin/sh
# Tests for `hrules update`, in plain sh, against throwaway repositories.
#
#   sh tests/update.sh
#   TEST_SH=dash dash tests/update.sh

cmd=update
. "$(dirname "$0")/helpers.sh"

# A repository with a kit installed and committed, the test kit unless
# another clone's script is given, and custom/ files of its own, nested ones
# included, as an adopted repository has.
installed_repo() {
  dir=$(new_repo "$1")
  "$sh_cmd" "${2:-$hrules}" install "$dir" >/dev/null
  mkdir -p "$dir/house-rules/custom/notes"
  printf 'This is %s.\n' "$1" > "$dir/house-rules/custom/about.md"
  printf 'A note of its own.\n' > "$dir/house-rules/custom/notes/one.md"
  git -C "$dir" add -A
  git_test -C "$dir" commit -q -m "adopt"
  printf '%s\n' "$dir"
}

# A newer kit: the test kit plus one commit that changes a kit file, adds one
# and retires one, and one commit outside the kit. The retired file and the
# edited one come from the kit itself, so the tests follow its layout.
newer=$(kit_clone newer-kit)
retired=$(git -C "$newer" ls-files 'house-rules/skills/*' | sed -n 1p)
edited=$(git -C "$newer" ls-files 'house-rules/skills/*' | sed -n 2p)
printf 'A newer line.\n' >> "$newer/house-rules/README.md"
printf '# Added\n' > "$newer/house-rules/added.md"
git -C "$newer" rm -q "$retired"
git -C "$newer" add house-rules
git_test -C "$newer" commit -q -m "a newer kit"
printf 'Outside the kit.\n' >> "$newer/LESSONS.md"
git -C "$newer" add LESSONS.md
git_test -C "$newer" commit -q -m "a change outside the kit"
newer_hrules="$newer/bin/hrules"

# Every path and checksum in a repository outside one folder.
snapshot_outside() {
  snapshot "$1" | grep -v "\./$2" || true
}

# --- Refusals ---------------------------------------------------------------

dir=$(new_repo no-kit)
expect_refusal "refuses a repository without an installed kit" "$dir" "has no installed kit" "$newer_hrules"

dir=$(new_repo hand-copied)
mkdir "$dir/house-rules"
printf '# Copied by hand\n' > "$dir/house-rules/README.md"
git -C "$dir" add house-rules
git_test -C "$dir" commit -q -m "copy the kit by hand"
expect_refusal "refuses a kit hrules didn't install, and says what to do" "$dir" \
  "has a house-rules/ that hrules didn't install, so there's nothing to update; move it aside, then run hrules install" "$newer_hrules"

dir=$(new_repo linked-kit)
"$sh_cmd" "$hrules" install "$(new_repo kit-elsewhere)" >/dev/null
ln -s "$work/kit-elsewhere/house-rules" "$dir/house-rules"
git -C "$dir" add house-rules
git_test -C "$dir" commit -q -m "link to a kit elsewhere"
expect_refusal "refuses a house-rules/ that is a link to a kit elsewhere" "$dir" \
  "has a house-rules/ that hrules didn't install" "$newer_hrules"

dir=$(installed_repo dirty)
printf 'changed\n' >> "$dir/README.md"
expect_refusal "refuses uncommitted changes" "$dir" "uncommitted changes" "$newer_hrules"

dir=$(installed_repo ignores-new-file)
printf 'added.md\n' > "$dir/.gitignore"
git -C "$dir" add .gitignore
git_test -C "$dir" commit -q -m "ignore added.md"
expect_refusal "refuses when git would ignore a file the newer kit adds" "$dir" \
  "git would ignore the kit file house-rules/added.md" "$newer_hrules"

# --- Moving only forward ---------------------------------------------------------

dir=$(installed_repo same-version)
before=$(snapshot "$dir")
out=$("$sh_cmd" "$hrules" update "$dir" 2>&1) && status=0 || status=$?
check "changes nothing when the installed version is already the clone's" \
  '[ "$status" -eq 0 ] && has "$out" "nothing to update" && [ "$(snapshot "$dir")" = "$before" ]'

dir=$(installed_repo from-newer-kit "$newer_hrules")
expect_refusal "refuses a kit clone older than the installed kit" "$dir" \
  "doesn't have the installed kit's commit"

# A clone that has the installed commit on another branch, while its main is
# behind it.
behind=$(kit_clone behind-kit)
git -C "$behind" fetch -q "$newer" main:newer-main
dir=$(installed_repo ahead-of-main "$newer_hrules")
expect_refusal "refuses when the installed version is ahead of the clone's main" "$dir" \
  "isn't in the history of the kit clone's main" "$behind/bin/hrules"

dir=$(installed_repo unknown-commit)
printf '%040d\n' 0 > "$dir/house-rules/VERSION"
git -C "$dir" add house-rules/VERSION
git_test -C "$dir" commit -q -m "a commit the clone doesn't know"
expect_refusal "refuses an installed commit the clone doesn't know" "$dir" \
  "doesn't have the installed kit's commit, 0000000000000000000000000000000000000000" "$newer_hrules"

# Names git would resolve, a tag-only version, an empty file, and hashes
# shorter or longer than the full 40 digits, the first two a real commit's
# prefix git would accept: none is a version hrules writes, so none is taken
# for the installed commit.
installed=$(git -C "$kit" rev-parse HEAD)
short7=$(printf '%s' "$installed" | cut -c1-7)
short39=$(printf '%s' "$installed" | cut -c1-39)
for version in HEAD main stable '' ' 1234567' "$short7" "$short39" "${installed}0"; do
  dir=$(installed_repo "not-a-version-$(printf '%s' "${version:-empty}" | tr -c 'a-z0-9' '-')")
  printf '%s\n' "$version" > "$dir/house-rules/VERSION"
  git -C "$dir" add house-rules/VERSION
  git_test -C "$dir" commit -q -m "a VERSION hrules didn't write"
  expect_refusal "refuses a VERSION hrules didn't write ('$version')" "$dir" \
    "which isn't a version hrules writes" "$newer_hrules"
done

dir=$(installed_repo windows-line-ending)
printf '%s\r\n' "$(cat "$dir/house-rules/VERSION")" > "$dir/house-rules/VERSION"
git -C "$dir" add house-rules/VERSION
git_test -C "$dir" commit -q -m "a VERSION with a carriage return"
check "reads a VERSION with a Windows line ending" '"$sh_cmd" "$newer_hrules" update "$dir" >/dev/null 2>&1'

# A tag that moved since the install: the installed commit, not the tag's
# current commit, decides whether there's anything to update.
tagged=$(kit_clone tagged-kit)
git -C "$tagged" tag stable
tagged_newer="$work/tagged-newer-kit"
git clone -q "$tagged" "$tagged_newer"
git -C "$tagged_newer" checkout -q -B main
mkdir -p "$tagged_newer/bin"
cp "$hrules" "$tagged_newer/bin/hrules"
printf 'After the tag.\n' >> "$tagged_newer/house-rules/README.md"
git -C "$tagged_newer" add house-rules
git_test -C "$tagged_newer" commit -q -m "after the tag"
git -C "$tagged_newer" tag -f stable >/dev/null
dir=$(installed_repo moved-tag "$tagged/bin/hrules")
out=$("$sh_cmd" "$tagged_newer/bin/hrules" update "$dir" 2>&1) || true
check "updates from the installed commit when its tag has moved" 'grep -q "After the tag." "$dir/house-rules/README.md"'

dir=$(installed_repo ignored-in-kit)
printf '*.local.md\n' > "$dir/.gitignore"
git -C "$dir" add .gitignore
git_test -C "$dir" commit -q -m "ignore local notes"
printf 'Mine.\n' > "$dir/house-rules/skills/notes.local.md"
expect_refusal "refuses an ignored file the update would delete" "$dir" \
  "holds a path git ignores, house-rules/skills/notes.local.md" "$newer_hrules"

dir=$(installed_repo two-ignored-in-kit)
printf '*.local.md\n' > "$dir/.gitignore"
git -C "$dir" add .gitignore
git_test -C "$dir" commit -q -m "ignore local notes"
printf 'Mine.\n' > "$dir/house-rules/skills/a.local.md"
printf 'Mine.\n' > "$dir/house-rules/b.local.md"
expect_refusal "names how many ignored paths the update would delete" "$dir" \
  "holds 2 paths git ignores, such as" "$newer_hrules"
check "says them for more than one" 'has "$out" "move or delete them first"'

dir=$(installed_repo ignored-in-custom)
printf '*.local.md\n' > "$dir/.gitignore"
git -C "$dir" add .gitignore
git_test -C "$dir" commit -q -m "ignore local notes"
printf 'Mine.\n' > "$dir/house-rules/custom/notes.local.md"
accented=$(printf 'caf\303\251.local.md')
printf 'Mine too.\n' > "$dir/house-rules/custom/$accented"
"$sh_cmd" "$newer_hrules" update "$dir" >/dev/null 2>&1 || true
check "keeps ignored files in custom/ through an update, accented names included" \
  'grep -q "A newer line." "$dir/house-rules/README.md" && [ "$(cat "$dir/house-rules/custom/notes.local.md")" = "Mine." ] && [ "$(cat "$dir/house-rules/custom/$accented")" = "Mine too." ]'

# --- Replacing the kit --------------------------------------------------------

dir=$(installed_repo updated)
custom_before=$(snapshot "$dir/house-rules/custom")
outside_before=$(snapshot_outside "$dir" house-rules)
head_before=$(git -C "$dir" rev-parse HEAD)
check "updates a clean installed repository" '"$sh_cmd" "$newer_hrules" update "$dir" >/dev/null 2>&1'

expected=$(git -C "$newer" ls-tree -r --name-only HEAD house-rules | grep -v '^house-rules/custom/' | sort)
copied=$(cd "$dir" && find house-rules -type f ! -name VERSION ! -path 'house-rules/custom/*' | sort)
check "holds exactly the newer kit's files, outside custom/" '[ "$copied" = "$expected" ]'
check "brings in a changed kit file" 'grep -q "A newer line." "$dir/house-rules/README.md"'
check "removes a file the newer kit retired" '[ ! -e "$dir/$retired" ]'
check "rewrites VERSION from git describe" \
  '[ "$(cat "$dir/house-rules/VERSION")" = "$(git -C "$newer" describe --tags --always --long --abbrev=40)" ]'
check "leaves custom/ byte-for-byte unchanged" '[ "$(snapshot "$dir/house-rules/custom")" = "$custom_before" ]'
check "changes nothing outside house-rules/" '[ "$(snapshot_outside "$dir" house-rules)" = "$outside_before" ]'
check "leaves no temporary folder behind" \
  '[ -z "$(cd "$dir" && find . -maxdepth 1 -name ".house-rules.*")" ]'
check "commits nothing" '[ "$(git -C "$dir" rev-parse HEAD)" = "$head_before" ]'

# A custom/ that is a link, here one whose target is missing, is renamed
# across like a folder and still points where it did.
dir=$(new_repo linked-custom)
"$sh_cmd" "$hrules" install "$dir" >/dev/null
ln -s ../elsewhere/custom "$dir/house-rules/custom"
git -C "$dir" add -A
git_test -C "$dir" commit -q -m "keep custom/ elsewhere"
before=$(snapshot "$dir/house-rules" | grep '\./custom')
"$sh_cmd" "$newer_hrules" update "$dir" >/dev/null 2>&1 || true
check "keeps a custom/ that is a link, even a dangling one" \
  'grep -q "A newer line." "$dir/house-rules/README.md" && [ "$(snapshot "$dir/house-rules" | grep "\./custom")" = "$before" ]'

# A custom/ that is an ignored link, to a folder kept outside the repository,
# isn't an ignored path the update would delete: it's renamed across.
mkdir -p "$work/custom-kept-elsewhere"
printf 'Kept elsewhere.\n' > "$work/custom-kept-elsewhere/about.md"
dir=$(new_repo ignored-custom-link)
"$sh_cmd" "$hrules" install "$dir" >/dev/null
printf 'house-rules/custom\n' > "$dir/.gitignore"
git -C "$dir" add -A
git_test -C "$dir" commit -q -m "install the kit, with custom/ kept elsewhere"
ln -s ../../custom-kept-elsewhere "$dir/house-rules/custom"
"$sh_cmd" "$newer_hrules" update "$dir" >/dev/null 2>&1 || true
check "keeps a custom/ that is an ignored link" \
  'grep -q "A newer line." "$dir/house-rules/README.md" && [ "$(readlink "$dir/house-rules/custom")" = ../../custom-kept-elsewhere ] && [ "$(cat "$dir/house-rules/custom/about.md")" = "Kept elsewhere." ]'

dir=$(installed_repo edited-kit-file)
printf 'A local edit.\n' >> "$dir/$edited"
git -C "$dir" add house-rules
git_test -C "$dir" commit -q -m "edit a kit file"
"$sh_cmd" "$newer_hrules" update "$dir" >/dev/null 2>&1 || true
check "overwrites an edit to a kit file, so the diff shows it" \
  '! grep -q "A local edit." "$dir/$edited" && has "$(git -C "$dir" diff -- "$edited")" "-A local edit."'

# --- Reporting ----------------------------------------------------------------

dir=$(installed_repo reported)
old=$(cat "$dir/house-rules/VERSION")
out=$("$sh_cmd" "$newer_hrules" update "$dir" 2>&1) || true
check "reports the old and new versions" \
  'has "$out" "Updated house-rules from $old to $(git -C "$newer" describe --tags --always --long --abbrev=40)"'
check "lists the kit's commits between the two versions" 'has "$out" "a newer kit"'
check "leaves out commits that don't touch the kit" '! has "$out" "a change outside the kit"'
check "reports that custom/ and the root are unchanged, and nothing is committed" \
  'has "$out" "custom/ and everything outside house-rules/ are unchanged, and nothing is committed."'

# A clone whose only new commit is outside the kit.
outside=$(kit_clone outside-only-kit)
printf 'Outside the kit.\n' >> "$outside/LESSONS.md"
git -C "$outside" add LESSONS.md
git_test -C "$outside" commit -q -m "only outside the kit"
dir=$(installed_repo outside-only)
out=$("$sh_cmd" "$outside/bin/hrules" update "$dir" 2>&1) || true
check "says when no commit changed the kit's files" 'has "$out" "only VERSION moves forward"'

# A clone whose only new commit changes the kit's own custom/.
custom_only=$(kit_clone custom-only-kit)
mkdir -p "$custom_only/house-rules/custom"
printf 'The kit repository'"'"'s own check.\n' >> "$custom_only/house-rules/custom/checks.md"
git -C "$custom_only" add house-rules/custom
git_test -C "$custom_only" commit -q -m "only the kit's own custom"
dir=$(installed_repo custom-only)
out=$("$sh_cmd" "$custom_only/bin/hrules" update "$dir" 2>&1) || true
check "leaves out commits to the kit's own custom/, which it never copies" \
  '! has "$out" "only the kit'"'"'s own custom" && has "$out" "only VERSION moves forward"'

# --- Stopping partway ------------------------------------------------------------

# An mv that fails on the calls listed in MV_FAIL_AT, counted across the run,
# and works on the rest, so each of the swap's renames can be made to fail in
# turn, and so can the renames that undo them.
mkdir "$work/failing-mv"
cat > "$work/failing-mv/mv" <<'EOF'
#!/bin/sh
n=$(cat "$MV_COUNT" 2>/dev/null || echo 0)
n=$((n + 1))
printf '%s\n' "$n" > "$MV_COUNT"
case " $MV_FAIL_AT " in *" $n "*) exit 1 ;; esac
exec /bin/mv "$@"
EOF
chmod +x "$work/failing-mv/mv"

for at in 1 2 3; do
  dir=$(installed_repo "fails-at-rename-$at")
  before=$(snapshot "$dir")
  if MV_COUNT="$work/mv-count-$at" MV_FAIL_AT=$at PATH="$work/failing-mv:$PATH" \
    "$sh_cmd" "$newer_hrules" update "$dir" >/dev/null 2>&1; then
    fail "puts the old kit back when rename $at fails: the update went ahead"
  elif [ "$(snapshot "$dir")" != "$before" ]; then
    fail "puts the old kit back when rename $at fails: the repository changed"
  else
    pass "puts the old kit back when rename $at fails"
  fi
done

# When rename 3 fails and so does the first rename that undoes it, the old
# kit can't be put back, so the staging folder, which holds custom/, is kept.
dir=$(installed_repo cannot-put-back)
out=$(MV_COUNT="$work/mv-count-put-back" MV_FAIL_AT="3 4" PATH="$work/failing-mv:$PATH" \
  "$sh_cmd" "$newer_hrules" update "$dir" 2>&1) || true
kept=$(cd "$dir" && find . -maxdepth 1 -name '.house-rules.*')
check "keeps the staging folder, custom/ included, when the old kit can't be put back" \
  'has "$out" "the update stopped partway" && [ -n "$kept" ] && [ -n "$(cd "$dir" && find "$kept" -path "*/custom/about.md")" ]'

# A folder in the old kit that can't be emptied leaves the staging folder
# behind once the new kit is in place. Root can empty any folder, so this
# runs only for other users.
if [ "$(id -u)" -ne 0 ]; then
  dir=$(installed_repo old-kit-stuck)
  chmod 555 "$dir/house-rules/skills"
  out=$("$sh_cmd" "$newer_hrules" update "$dir" 2>&1) && status=0 || status=$?
  check "reports a staging folder it can't remove, without failing the update" \
    '[ "$status" -eq 0 ] && has "$out" "the update worked, but" && has "$out" "Updated house-rules from" && grep -q "A newer line." "$dir/house-rules/README.md"'
fi

# A tar slow enough for the update to be interrupted while it stages the kit.
mkdir "$work/slow-tar"
printf '#!/bin/sh\nsleep 2\nexit 1\n' > "$work/slow-tar/tar"
chmod +x "$work/slow-tar/tar"

dir=$(installed_repo interrupted)
before=$(snapshot "$dir")
PATH="$work/slow-tar:$PATH" "$sh_cmd" "$newer_hrules" update "$dir" >/dev/null 2>&1 &
pid=$!
# Wait until the staging folder exists, so the signal lands mid-update and
# not before it starts, however fast or slow the machine is.
tries=0
while [ -z "$(cd "$dir" && find . -maxdepth 1 -name '.house-rules.*')" ] && [ "$tries" -lt 50 ]; do
  sleep 0.1
  tries=$((tries + 1))
done
started=$(cd "$dir" && find . -maxdepth 1 -name '.house-rules.*')
kill -TERM "$pid" 2>/dev/null || true
wait "$pid" 2>/dev/null || true
check "leaves the repository as it was when interrupted" '[ -n "$started" ] && [ "$(snapshot "$dir")" = "$before" ]'

# ---------------------------------------------------------------------------

finish
