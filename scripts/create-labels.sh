#!/usr/bin/env bash
# Creates the labels the lead uses. Run once, from the workspace root.
# Add one repo:<name> label per imported repo by passing the names as arguments.
set -euo pipefail
repo="$(gh repo view --json nameWithOwner -q .nameWithOwner)"
mk() { gh label create "$1" -R "$repo" --color "$2" --description "$3" --force; }
mk "priority:now"   B60205 "Work on this first"
mk "priority:next"  FBCA04 "Work on this after now"
mk "priority:later" C5DEF5 "Not yet scheduled"
mk "in-progress"    0E8A16 "A code agent is working on it"
mk "in-review"      5319E7 "Back from the code agent, awaiting review and merge decision"
mk "shelved"        6A737D "Stopped part-way; resumes from its branch and Handover comment"
for name in "$@"; do mk "repo:$name" 1D76DB "Changes the $name repo"; done
echo "labels ready in $repo"
