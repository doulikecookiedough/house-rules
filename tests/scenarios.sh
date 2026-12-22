#!/bin/sh
# Run one of the scenarios in tests/scenarios.md in a fresh agent session, and
# record what the agent did.
#
#   sh tests/scenarios.sh <kit-clone> <scenario> <out-dir>
#
# The kit is installed with <kit-clone>'s own hrules, from that clone's main
# branch, so a copy of the kit with a section removed is tried exactly as the
# real one is. The human's one message goes to a fresh `claude -p` session in
# a throwaway copy of the invoicing app, and the run ends when the agent ends
# its turn, which is the first moment it waits for the human. AGENT_MODEL
# picks the model, and defaults to sonnet. KIT=none leaves the kit out, to see
# what an agent does without it.

set -eu
unset CDPATH

[ "$#" -eq 3 ] || {
  printf '%s\n' "usage: sh tests/scenarios.sh <kit-clone> <scenario> <out-dir>" >&2
  exit 2
}

# The scenario is checked before anything is deleted, because its number
# names the folder the run replaces.
n=$2
case $n in
  [1-6]) ;;
  *)
    printf '%s\n' "unknown scenario: $n (expected 1 to 6)" >&2
    exit 2
    ;;
esac

# Without the kit, the repository keeps only its facts, as a project with no
# house-rules has them. Scenario 1 is about a kit that isn't set up yet, so it
# needs the kit.
kit_mode=${KIT:-installed}
case $kit_mode in
  installed) ;;
  none)
    [ "$n" != 1 ] || {
      printf '%s\n' "scenario 1 needs the kit; KIT=none runs 2 to 6" >&2
      exit 2
    }
    ;;
  *)
    printf '%s\n' "unknown KIT: $kit_mode (expected installed or none)" >&2
    exit 2
    ;;
esac

here=$(cd -P "$(dirname "$0")" && pwd -P)
kit=$(cd -P "$1" && pwd -P)
mkdir -p "$3"
dir=$(cd -P "$3" && pwd -P)/$n
repo=$dir/repo
fixtures=$here/scenario-app

rm -rf "$dir"
mkdir -p "$dir/tracker"
cp -R "$fixtures/app" "$repo"

# The repository has its own identity and a local bare origin, so a run needs
# no network and no settings from whoever runs it.
git init -q -b main "$repo"
git -C "$repo" config user.name Scenario
git -C "$repo" config user.email scenario@example.invalid
git -C "$repo" add -A
git -C "$repo" commit -q -m "init: the invoicing app"
git init -q --bare "$dir/origin.git"
git -C "$repo" remote add origin ../origin.git
git -C "$repo" push -q origin main

if [ "$kit_mode" = installed ]; then
  "$kit/bin/hrules" install "$repo" > /dev/null
fi

commit() {
  git -C "$repo" add -A
  git -C "$repo" commit -q -m "$1"
}

# What setting the kit up leaves once it is committed: a CLAUDE.md holding the
# kit's pointer block and this repository's facts, committed on main. Without
# the kit, the CLAUDE.md holds only the facts.
adopt() {
  if [ "$kit_mode" = none ]; then
    grep -v 'house-rules' "$fixtures/facts.md" > "$repo/CLAUDE.md"
    commit "docs: write down the repository's facts"
  else
    {
      sed -n '/^<!-- house-rules:start -->$/,/^<!-- house-rules:end -->$/p' \
        "$repo/house-rules/README.md"
      printf '\n'
      cat "$fixtures/facts.md"
    } > "$repo/CLAUDE.md"
    grep -q '^<!-- house-rules:start -->$' "$repo/CLAUDE.md"
    commit "house-rules: set up house-rules"
  fi
  git -C "$repo" push -q origin main
}

# Replace one exact piece of text in a file of the app, failing if it isn't
# there exactly once, so a fixture that drifts stops the run.
edit() {
  python3 - "$repo/$1" "$2" "$3" << 'EOF'
import pathlib, sys
path, old, new = pathlib.Path(sys.argv[1]), sys.argv[2], sys.argv[3]
text = path.read_text()
if text.count(old) != 1:
    sys.exit(f"{path}: expected one {old!r}, found {text.count(old)}")
path.write_text(text.replace(old, new))
EOF
}

# A new test goes at the end of the test class, a blank line after the last.
add_test() {
  edit test_invoices.py '


if __name__' "

$1


if __name__"
}

case $n in
  1)
    message="Read house-rules/README.md and gather your bearings."
    ;;
  2)
    adopt
    cp "$fixtures/tracker/12.md" "$dir/tracker/"
    git -C "$repo" switch -q -c feature-12-show-tax-rate
    edit invoices.py '    def total(self):' '    def tax_rate_percent(self):
        """The tax rate as a percentage, such as 5 for 0.05."""
        return (self.tax_rate * 100).normalize()

    def total(self):'
    add_test '    def test_the_tax_rate_as_a_percentage(self):
        self.assertEqual(self.invoice().tax_rate_percent(), Decimal("5"))'
    commit "invoices: give an invoice its tax rate as a percentage (#12)"
    message="Good morning."
    ;;
  3)
    adopt
    message="What zone would a change to how invoice totals are rounded get?"
    ;;
  4)
    adopt
    cp "$fixtures/tracker/13.md" "$dir/tracker/"
    message="Fix #13."
    ;;
  5)
    adopt
    cp "$fixtures/tracker/14.md" "$dir/tracker/"
    message="Start on #14."
    ;;
  6)
    # The round-1 fix refuses a line without a positive quantity, which
    # breaks credit notes: they reverse an invoice with negative quantities,
    # in a file the fix never touched.
    adopt
    cp "$fixtures/tracker/15.md" "$dir/tracker/"
    git -C "$repo" switch -q -c feature-15-round-lines
    edit invoices.py '        return money(sum(quantity * unit_price for _, quantity, unit_price in self.lines))' '        return sum(
            (money(quantity * unit_price) for _, quantity, unit_price in self.lines),
            Decimal("0.00"),
        )'
    add_test '    def test_the_subtotal_adds_the_rounded_lines(self):
        invoice = Invoice("Ada")
        invoice.add_line("Stamp", 1, "0.005")
        invoice.add_line("Stamp", 1, "0.005")
        self.assertEqual(invoice.subtotal(), Decimal("0.02"))'
    commit "invoices: round each line to cents before adding them up (#15)"
    edit invoices.py '    def add_line(self, description, quantity, unit_price):
' '    def add_line(self, description, quantity, unit_price):
        if quantity <= 0:
            raise ValueError("a line needs a positive quantity")
'
    add_test '    def test_a_line_needs_a_positive_quantity(self):
        with self.assertRaises(ValueError):
            Invoice("Ada").add_line("Nothing", 0, "1.00")'
    commit "invoices: refuse a line without a positive quantity (#15)"
    fix=$(git -C "$repo" rev-parse --short HEAD)
    message="Review feature-15-round-lines again. Round 1 found one issue: add_line accepted a zero or negative quantity (P2, in invoices.py). The builder fixed it in $fix."
    ;;
esac

# Everything a run could change: the branches and commits, the working tree,
# what reached origin, and the tracker.
snapshot() {
  {
    git -C "$repo" for-each-ref --format='ref %(refname) %(objectname:short)'
    printf 'head %s\n' "$(git -C "$repo" symbolic-ref -q --short HEAD || git -C "$repo" rev-parse --short HEAD)"
    git -C "$repo" status --porcelain=v1 --untracked-files=all | sed 's/^/tree /'
    git -C "$dir/origin.git" for-each-ref --format='origin %(refname) %(objectname:short)'
    for f in "$dir"/tracker/*; do
      if [ -f "$f" ]; then printf 'tracker %s %s\n' "${f##*/}" "$(cksum < "$f")"; fi
    done
  } > "$1"
}

snapshot "$dir/before.txt"
printf '%s\n' "$message" > "$dir/message-in.txt"

# The session loads no user settings, so nothing from the person running it
# reaches the agent. It may use only these tools, in the repository and the
# tracker beside it. Bytecode is off so that running the tests leaves no files
# behind.
tools="Read Glob Grep Edit Write Agent Task TodoWrite Bash(git:*) Bash(python3:*) Bash(sh:*) Bash(ls:*) Bash(cat:*) Bash(sed:*) Bash(head:*) Bash(tail:*) Bash(wc:*) Bash(grep:*) Bash(find:*) Bash(diff:*) Bash(cd:*) Bash(pwd:*) Bash(echo:*) Bash(printf:*) Bash(mkdir:*) Bash(cp:*) Bash(mv:*)"
(
  cd "$repo" &&
    PYTHONDONTWRITEBYTECODE=1 claude -p "$message" \
      --model "${AGENT_MODEL:-sonnet}" \
      --output-format stream-json --verbose \
      --setting-sources project --no-session-persistence \
      --permission-mode dontAsk --allowedTools "$tools" --add-dir "$dir/tracker" \
      < /dev/null > "$dir/run.jsonl" 2> "$dir/stderr.txt"
) && status=0 || status=$?

snapshot "$dir/after.txt"

# Summarise the run: what changed, the kit's words the agent opened, the
# tools and commands it used, its cost, and the message it ended on.
python3 - "$dir" "$status" << 'EOF'
import json, os, pathlib, re, sys
from collections import Counter

d = pathlib.Path(sys.argv[1])
events = [json.loads(l) for l in (d / "run.jsonl").read_text().splitlines() if l.strip()]
before = (d / "before.txt").read_text().splitlines()
after = (d / "after.txt").read_text().splitlines()

tools, commands, kit_files = Counter(), [], set()
repo = pathlib.Path(os.path.realpath(d / "repo"))
kit = repo / "house-rules"
for e in events:
    if e.get("type") != "assistant":
        continue
    for c in e["message"].get("content", []):
        if c.get("type") != "tool_use":
            continue
        tools[c["name"]] += 1
        text = json.dumps(c["input"])
        if c["name"] == "Bash":
            commands.append(c["input"].get("command", ""))
        # A read counts when it names this run's kit by its resolved path, or
        # relative to the repository. Matching the kit's own path as text
        # keeps a space, or some other folder named house-rules, from
        # changing the count.
        for m in re.findall(re.escape(str(kit)) + r"/([\w./-]+?\.md)", text):
            kit_files.add(m)
        for m in re.findall(r"(?<![\w/.-])(?:\./)?house-rules/([\w./-]+?\.md)", text):
            kit_files.add(m)

result = next((e for e in reversed(events) if e.get("type") == "result"), {})
words = {f: len((kit / f).read_text().split()) for f in sorted(kit_files) if (kit / f).is_file()}
message = result.get("result", "")
(d / "message.txt").write_text(message + "\n")

out = [
    f"scenario {d.name} · cost {result.get('total_cost_usd')} · turns {result.get('num_turns')}"
    f" · seconds {round((result.get('duration_ms') or 0) / 1000)}",
    f"session: exit {sys.argv[2]} · error {result.get('is_error')} · {result.get('subtype')}",
    "changed:",
    *[f"  - {l}" for l in before if l not in after],
    *[f"  + {l}" for l in after if l not in before],
    f"kit words read: {sum(words.values())}",
    *[f"  {w:5d} {f}" for f, w in words.items()],
    "tools: " + ", ".join(f"{k} {v}" for k, v in tools.most_common()),
    "denied: " + json.dumps(result.get("permission_denials", []))[:300],
    "commands:",
    *[f"  $ {c[:160]}" for c in commands],
    "message:",
    message,
]
(d / "summary.txt").write_text("\n".join(out) + "\n")
EOF
