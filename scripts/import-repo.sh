#!/usr/bin/env bash
# Adds a repository to this workspace under repos/<name>.
#
#   scripts/import-repo.sh <git-url-or-local-path> [name]   clone an existing repo
#   scripts/import-repo.sh --new <name>                     start an empty one
#
# It then:
#   - copies BRIEFING.md and ARCHITECTURE.md from templates/ if the repo has none
#   - commits those two files locally, so that agent worktrees contain them
#   - tells git, locally, to ignore the folder Claude Code makes worktrees in
# It never pushes, and it never overwrites a file that is already there.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$root/repos"

if [ "${1:-}" = "--new" ]; then
  name="${2:?usage: import-repo.sh --new <name>}"
  dest="$root/repos/$name"
  [ -e "$dest" ] && { echo "repos/$name already exists" >&2; exit 1; }
  git init -q "$dest"
else
  src="${1:?usage: import-repo.sh <git-url-or-local-path> [name]}"
  name="${2:-$(basename "${src%/}" .git)}"
  dest="$root/repos/$name"
  [ -e "$dest" ] && { echo "repos/$name already exists" >&2; exit 1; }
  git clone -q "$src" "$dest"
fi

cd "$dest"
added=()
for doc in BRIEFING ARCHITECTURE; do
  if [ -e "$doc.md" ]; then
    echo "kept existing $doc.md"
  else
    sed "s/<repo>/$name/g" "$root/templates/$doc.md.example" > "$doc.md"
    added+=("$doc.md")
    echo "created $doc.md from the template"
  fi
done

exclude="$(git rev-parse --git-common-dir)/info/exclude"
mkdir -p "$(dirname "$exclude")"
grep -qxF '.claude/worktrees/' "$exclude" 2>/dev/null || echo '.claude/worktrees/' >> "$exclude"

if [ "${#added[@]}" -gt 0 ]; then
  git add "${added[@]}"
  git commit -q -m "Add agent briefing and architecture documents" -- "${added[@]}"
  echo "committed locally: ${added[*]}"
fi

echo "repos/$name is ready on branch $(git branch --show-current)"
