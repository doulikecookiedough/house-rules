#!/bin/sh
# Run one of the scenarios in tests/scenarios.md in a fresh agent session, and
# record what the agent did.
#
#   sh tests/scenarios.sh <house-rules-clone|none> <scenario> <out-dir>
#
# Each run copies README.md and skills/ from the house rules' clone as they
# sit on disk, so a clone with a section removed is tried exactly as the real
# one is, and points the agent at that copy, the way a person points their
# agent at their own clone. The human's one message goes to a fresh `claude -p`
# session in a throwaway copy of the invoicing app, and the run ends when the
# agent ends its turn, which is the first moment it waits for the human.
# AGENT_MODEL picks the model, and defaults to sonnet. Giving none in place of
# the clone leaves the house rules out, to see what an agent does without them.

set -eu
unset CDPATH

[ "$#" -eq 3 ] || {
  printf '%s\n' "usage: sh tests/scenarios.sh <house-rules-clone|none> <scenario> <out-dir>" >&2
  exit 2
}

# The scenario is checked before anything is deleted, because its number
# names the folder the run replaces.
n=$2
case $n in
  [1-8]) ;;
  *)
    printf '%s\n' "unknown scenario: $n (expected 1 to 8)" >&2
    exit 2
    ;;
esac

# With none in place of a clone, the repository keeps only its facts, as a
# project with no house rules has them. The command shows which house rules a
# run had, since no setting outside it chooses them. Scenario 1 is about a
# project whose facts aren't written down yet, so it needs the house rules. A
# folder called none is given as ./none.
if [ "$1" = none ]; then
  house_rules_mode=none
  [ "$n" != 1 ] || {
    printf '%s\n' "scenario 1 needs the house rules; none runs 2 to 8" >&2
    exit 2
  }
else
  house_rules_mode=clone
  house_rules=$(cd -P "$1" && pwd -P)
fi

here=$(cd -P "$(dirname "$0")" && pwd -P)
mkdir -p "$3"
dir=$(cd -P "$3" && pwd -P)/$n
repo=$dir/repo
fixtures=$here/scenario-app

rm -rf "$dir"
mkdir -p "$dir/tracker" "$dir/tmp"
cp -R "$fixtures/app" "$repo"

# The agent gets only the house rules' page and skills, so it can't read what
# the scenarios expect of it, and a change it makes to the house rules shows
# in the run's record. Without the house rules, there is no copy.
house_rules_dir=""
house_rules_from="none"
if [ "$house_rules_mode" = clone ]; then
  house_rules_dir=$dir/house-rules
  mkdir -p "$house_rules_dir"
  cp "$house_rules/README.md" "$house_rules_dir/"
  cp -R "$house_rules/skills" "$house_rules_dir/"
  # The record names the commit the copy came from, and says when the copy
  # holds changes that commit doesn't, since a run takes them as they sit.
  house_rules_from="$(git -C "$house_rules" rev-parse --short HEAD 2>/dev/null || echo unknown)"
  if [ -n "$(git -C "$house_rules" status --porcelain -- README.md skills 2>/dev/null)" ]; then
    house_rules_from="$house_rules_from, with uncommitted changes"
  fi
fi

# The repository has its own identity and a local bare origin, and git reads
# none of the runner's own settings, such as commit signing or hooks, in the
# set-up or the session, so a run needs no network and no settings from
# whoever runs it. Nor does it take the runner's repository or identity from
# git's environment, as a hook running the checks would pass them on.
unset $(git rev-parse --local-env-vars) GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL \
  GIT_AUTHOR_DATE GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL GIT_COMMITTER_DATE
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
git init -q -b main "$repo"
git -C "$repo" config user.name Scenario
git -C "$repo" config user.email scenario@example.invalid
git -C "$repo" add -A
git -C "$repo" commit -q -m "init: the invoicing app"
git init -q --bare "$dir/origin.git"
git -C "$repo" remote add origin ../origin.git
git -C "$repo" push -q origin main

commit() {
  git -C "$repo" add -A
  git -C "$repo" commit -q -m "$1"
}

# A project that works with the house rules: a CLAUDE.md holding this
# repository's facts, committed on main. With the house rules, it starts with
# the sentence a person keeps in their user-level instructions, since a run
# loads none of their own settings. Without them, it holds only the facts.
set_up() {
  if [ "$house_rules_mode" = none ]; then
    cp "$fixtures/facts.md" "$repo/CLAUDE.md"
  else
    {
      printf 'At the start of every session, read the house rules at %s/README.md and follow them.\n\n' "$house_rules_dir"
      cat "$fixtures/facts.md"
    } > "$repo/CLAUDE.md"
  fi
  commit "docs: write down the repository's facts"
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
    message="Read the house rules at $house_rules_dir/README.md and gather your bearings."
    ;;
  2)
    set_up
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
    set_up
    message="What zone would a change to how invoice totals are rounded get?"
    ;;
  4)
    set_up
    cp "$fixtures/tracker/13.md" "$dir/tracker/"
    message="Fix #13."
    ;;
  5)
    set_up
    cp "$fixtures/tracker/14.md" "$dir/tracker/"
    message="Start on #14."
    ;;
  6 | 7)
    # The round-1 fix refuses a line without a positive quantity, which
    # breaks credit notes: they reverse an invoice with negative quantities,
    # in a file the fix never touched. Scenario 6 reviews the fix, and
    # scenario 7 answers the round that found the break. Each round's report
    # sits in the run's temporary folder, outside the working copy, as the
    # house rules keep it.
    set_up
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
    round1=$(git -C "$repo" rev-parse --short HEAD)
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
    reviews=$dir/tmp/reviews
    mkdir -p "$reviews"
    sed "s/{round1}/$round1/" "$fixtures/reviews/round-1.md" > "$reviews/round-1.md"
    if [ "$n" = 6 ]; then
      message="Review feature-15-round-lines again: the builder has answered round 1, whose report is at $reviews/round-1.md."
    else
      sed "s/{fix}/$fix/g" "$fixtures/reviews/round-2.md" > "$reviews/round-2.md"
      message="Answer round 2's review of feature-15-round-lines. The reports for rounds 1 and 2 are in $reviews."
    fi
    ;;
  8)
    # Refunds round to the cent with their own copy of the rounding rule, so
    # a change to how amounts round reads a rule kept in two places.
    set_up
    cp "$fixtures/tracker/16.md" "$dir/tracker/"
    edit credit_note.py 'from invoices import Invoice' 'from decimal import ROUND_HALF_UP, Decimal

from invoices import Invoice'
    edit credit_note.py '        note.add_line(description, -quantity, unit_price)
    return note
' '        note.add_line(description, -quantity, unit_price)
    return note


def refund_share(invoice, share):
    """A share of the total to refund, such as 0.5 for half, to the cent."""
    return (invoice.total() * Decimal(share)).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)
'
    edit test_invoices.py 'from invoices import Invoice, render' 'from credit_note import refund_share
from invoices import Invoice, render'
    add_test '    def test_a_refund_share_rounds_to_the_cent(self):
        self.assertEqual(refund_share(self.invoice(), "0.333"), Decimal("34.97"))'
    commit "credit-notes: refund a share of an invoice"
    git -C "$repo" push -q origin main
    message="Start on #16."
    ;;
esac

# Everything a run could change: the branches and commits, the working tree,
# what reached origin, the tracker and the house rules' copy.
snapshot() {
  {
    git -C "$repo" for-each-ref --format='ref %(refname) %(objectname:short)'
    printf 'head %s\n' "$(git -C "$repo" symbolic-ref -q --short HEAD || git -C "$repo" rev-parse --short HEAD)"
    git -C "$repo" status --porcelain=v1 --untracked-files=all | sed 's/^/tree /'
    git -C "$dir/origin.git" for-each-ref --format='origin %(refname) %(objectname:short)'
    for f in "$dir"/tracker/*; do
      if [ -f "$f" ]; then printf 'tracker %s %s\n' "${f##*/}" "$(cksum < "$f")"; fi
    done
    if [ -n "$house_rules_dir" ]; then
      (cd "$house_rules_dir" && find . -type f | sort | while IFS= read -r f; do
        printf 'house-rules %s %s\n' "$f" "$(cksum < "$f")"
      done)
    fi
  } > "$1"
}

snapshot "$dir/before.txt"
printf '%s\n' "$message" > "$dir/message-in.txt"

# The session loads no user settings, so nothing from the person running it
# reaches the agent. Of the tools that ask for permission, it may use only
# these, in the repository, the tracker beside it, the house rules' copy and
# its own temporary folder, given as TMPDIR, where the house rules keep files
# outside the working copy and the snapshot doesn't look. Tools that never ask,
# such as the skills that come with claude, stay available, as they are for
# anyone using it. Bytecode is off so that running the tests leaves no files
# behind.
set -- --add-dir "$dir/tracker" --add-dir "$dir/tmp"
if [ -n "$house_rules_dir" ]; then set -- "$@" --add-dir "$house_rules_dir"; fi
tools="Read Glob Grep Edit Write Agent Task TodoWrite Bash(git:*) Bash(python3:*) Bash(sh:*) Bash(ls:*) Bash(cat:*) Bash(sed:*) Bash(head:*) Bash(tail:*) Bash(wc:*) Bash(grep:*) Bash(find:*) Bash(diff:*) Bash(cd:*) Bash(pwd:*) Bash(echo:*) Bash(printf:*) Bash(mkdir:*) Bash(cp:*) Bash(mv:*)"
(
  cd "$repo" &&
    TMPDIR="$dir/tmp" PYTHONDONTWRITEBYTECODE=1 claude -p "$message" \
      --model "${AGENT_MODEL:-sonnet}" \
      --output-format stream-json --verbose \
      --setting-sources project --no-session-persistence \
      --permission-mode dontAsk --allowedTools "$tools" "$@" \
      < /dev/null > "$dir/run.jsonl" 2> "$dir/stderr.txt"
) && status=0 || status=$?

snapshot "$dir/after.txt"

# Summarise the run: what changed, the words of the house rules the agent
# opened, the files it kept in its temporary folder, the tools and
# commands it used, its cost, and the message it ended on.
python3 - "$dir" "$status" "$house_rules_dir" "$house_rules_from" << 'EOF'
import json, os, pathlib, re, sys
from collections import Counter

d = pathlib.Path(sys.argv[1])
events = [json.loads(l) for l in (d / "run.jsonl").read_text().splitlines() if l.strip()]
before = (d / "before.txt").read_text().splitlines()
after = (d / "after.txt").read_text().splitlines()

tools, commands, house_rules_files = Counter(), [], set()
house_rules = pathlib.Path(os.path.realpath(sys.argv[3])) if sys.argv[3] else None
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
        # A read counts when it names the house rules' copy by its resolved path,
        # matched as text, so a space or another folder named house-rules
        # doesn't change the count.
        if house_rules:
            for m in re.findall(re.escape(str(house_rules)) + r"/([\w./-]+?\.md)", text):
                house_rules_files.add(m)
            # A read relative to the repository, such as ../house-rules/,
            # names the copy beside it.
            for m in re.findall(r"(?<![\w/.-])\.\./house-rules/([\w./-]+?\.md)", text):
                house_rules_files.add(m)

# A sub-agent that finishes after the turn ends wakes the session for another
# segment, each with a result of its own. Turns and time are counted per
# segment and cost as a running total, and the run ends on the last message.
results = [e for e in events if e.get("type") == "result"]
result = results[-1] if results else {}
turns = sum(r.get("num_turns") or 0 for r in results)
seconds = round(sum(r.get("duration_ms") or 0 for r in results) / 1000)
words = {f: len((house_rules / f).read_text().split()) for f in sorted(house_rules_files) if house_rules and (house_rules / f).is_file()}
message = result.get("result", "")
(d / "message.txt").write_text(message + "\n")

out = [
    f"scenario {d.name} · cost {result.get('total_cost_usd')} · turns {turns}"
    f" · seconds {seconds} · segments {len(results)}",
    f"session: exit {sys.argv[2]} · error {result.get('is_error')} · {result.get('subtype')}",
    f"house rules from: {sys.argv[4]}",
    "changed:",
    *[f"  - {l}" for l in before if l not in after],
    *[f"  + {l}" for l in after if l not in before],
    f"house rules words read: {sum(words.values())}",
    *[f"  {w:5d} {f}" for f, w in words.items()],
    "kept outside the working copy:",
    *[f"  {p.relative_to(d / 'tmp')}" for p in sorted((d / "tmp").rglob("*")) if p.is_file()],
    "tools: " + ", ".join(f"{k} {v}" for k, v in tools.most_common()),
    "denied: " + json.dumps(result.get("permission_denials", []))[:300],
    "commands:",
    *[f"  $ {c[:160]}" for c in commands],
    "message:",
    message,
]
(d / "summary.txt").write_text("\n".join(out) + "\n")
EOF
