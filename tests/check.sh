#!/bin/sh
# The fast checks in AGENTS.md: every relative link written as [text](path)
# points at a file that exists and every #anchor at a heading in it, the
# scenario script parses, and every scenario builds. The builds use a
# stand-in `claude` that prints one result and exits, so no agent session
# starts.
#
#   sh tests/check.sh
#
# A Mermaid diagram has no checker without Node, so it's checked in GitHub's
# preview of the page instead.

set -eu
unset CDPATH

root=$(cd -P "$(dirname "$0")/.." && pwd -P)
cd "$root"
failed=0

# A link inside a code block or inline code is an example rather than a link,
# so code is skipped, though a heading's inline code stays in its anchor.
# Anchors follow GitHub's rule: lowercase, punctuation dropped, each space a
# hyphen, and a repeated heading numbered from -1. A target must be one of the
# repository's own files or folders, matched with its case, as GitHub matches
# it, since a disk that ignores case, or a path outside the repository, would
# pass a link GitHub can't follow. Untracked files count, so a new page is
# checked before it's committed, and a page deleted but not yet committed
# doesn't.
python3 - << 'EOF' || failed=1
import pathlib, posixpath, re, subprocess, sys

FENCE = re.compile(r"^(`{3,}).*?^\1[^\n]*$", re.S | re.M)
CODE = re.compile(r"`[^`\n]+`")


def prose(path):
    return CODE.sub("", FENCE.sub("", path.read_text(encoding="utf-8")))


def anchors(path):
    seen, found = {}, set()
    headings = FENCE.sub("", path.read_text(encoding="utf-8"))
    for heading in re.findall(r"^#+ (.+)$", headings, re.M):
        slug = re.sub(r"[^\w\- ]", "", heading.strip().lower()).replace(" ", "-")
        n = seen.get(slug, 0)
        found.add(slug if n == 0 else f"{slug}-{n}")
        seen[slug] = n + 1
    return found


files = [name for name in subprocess.run(
    ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"],
    capture_output=True, text=True, check=True,
).stdout.split("\0") if name and pathlib.Path(name).is_file()]
known = set(files)
for name in files:
    known.update(str(folder) for folder in pathlib.PurePosixPath(name).parents)
links = broken = 0
for name in files:
    if not name.endswith(".md"):
        continue
    for target in re.findall(r"\]\(([^)\s]+)\)", prose(pathlib.Path(name))):
        if re.match(r"[a-z]+:", target):
            continue
        links += 1
        file, _, anchor = target.partition("#")
        dest = posixpath.normpath(posixpath.join(posixpath.dirname(name), file)) if file else name
        if dest not in known:
            print(f"missing: {name} -> {target}")
            broken += 1
        elif anchor and dest.endswith(".md") and anchor not in anchors(pathlib.Path(dest)):
            print(f"no such heading: {name} -> {target}")
            broken += 1
print(f"links: {links} checked, {broken} broken")
sys.exit(1 if broken else 0)
EOF

if sh -n tests/scenarios.sh; then
  echo "scenario script: parses"
else
  failed=1
fi

# Every scenario's set-up runs in full, so a fixture that has drifted from
# the app stops here rather than in a paid session. The set is whatever
# scenarios.sh accepts, so a new scenario is built without changing this.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin"
cat > "$tmp/bin/claude" << 'EOF'
#!/bin/sh
printf '%s\n' '{"type":"result","result":"stub"}'
EOF
chmod +x "$tmp/bin/claude"
# A stand-in that can't run, such as one in a temporary folder mounted
# noexec, makes the shell carry on down the PATH to the real `claude`, which
# would start a session for every scenario. So it's run once by its own path
# first, and the builds don't start unless it answers.
if [ "$("$tmp/bin/claude" 2> /dev/null)" != '{"type":"result","result":"stub"}' ]; then
  echo "scenarios: not built, since the stand-in claude in $tmp/bin can't run"
  exit 1
fi
n=1
built=0
without=0
while [ "$n" -lt 100 ]; do
  if PATH="$tmp/bin:$PATH" sh tests/scenarios.sh . "$n" "$tmp/runs" > "$tmp/log" 2>&1; then
    built=$((built + 1))
  elif grep -q '^unknown scenario' "$tmp/log"; then
    break
  else
    echo "scenario $n failed to build:"
    tail -n 5 "$tmp/log"
    failed=1
  fi
  # Each is built without the house rules too, as a baseline run has it,
  # apart from one that refuses because it needs them.
  if PATH="$tmp/bin:$PATH" sh tests/scenarios.sh none "$n" "$tmp/runs" > "$tmp/log" 2>&1; then
    without=$((without + 1))
  elif ! grep -q 'needs the house rules' "$tmp/log"; then
    echo "scenario $n failed to build without the house rules:"
    tail -n 5 "$tmp/log"
    failed=1
  fi
  n=$((n + 1))
done
echo "scenarios: $built of $((n - 1)) built, and $without without the house rules"

exit "$failed"
