#!/bin/sh
# Adds a repository to this workspace under repos/<name>.
#
#   sh scripts/import-repo.sh <git-url-or-local-path> [name]   clone an existing repo
#   sh scripts/import-repo.sh --new <name>                     start an empty one
#
# It then:
#   - copies BRIEFING.md and ARCHITECTURE.md from templates/ if the repo has none
#   - commits those files locally, so that agent worktrees contain them
#   - tells git, locally, to ignore the folder Claude Code makes worktrees in
# It never pushes, and it never overwrites a file that is already there.
#
# Written for plain POSIX sh so that it behaves the same under sh, bash and zsh.

set -eu

fail() {
  echo "import-repo: $1" >&2
  exit 1
}

usage() {
  echo "usage: sh scripts/import-repo.sh <git-url-or-local-path> [name]" >&2
  echo "       sh scripts/import-repo.sh --new <name>" >&2
  exit 1
}

command -v git >/dev/null 2>&1 || fail "git is not installed"

script_dir=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$script_dir/.." && pwd)
[ -d "$root/templates" ] || fail "cannot find templates/ beside scripts/ (looked in $root)"
mkdir -p "$root/repos"

[ $# -ge 1 ] || usage

if [ "$1" = "--new" ]; then
  [ $# -ge 2 ] || usage
  name=$2
  dest="$root/repos/$name"
  [ ! -e "$dest" ] || fail "repos/$name already exists; move it aside or choose another name"
  git init -q "$dest" || fail "git init failed for repos/$name"
else
  src=$1
  if [ $# -ge 2 ]; then
    name=$2
  else
    trimmed=${src%/}
    name=$(basename "$trimmed" .git)
  fi
  [ -n "$name" ] || fail "could not work out a folder name from '$src'; pass one as the second argument"
  dest="$root/repos/$name"
  [ ! -e "$dest" ] || fail "repos/$name already exists; move it aside or choose another name"
  echo "cloning $src into repos/$name"
  git clone -q "$src" "$dest" || fail "git clone failed. For a private GitHub repo, run: gh auth setup-git"
fi

cd "$dest"

added=""
for doc in BRIEFING ARCHITECTURE; do
  if [ -e "$doc.md" ]; then
    echo "kept existing $doc.md"
  else
    [ -f "$root/templates/$doc.md.example" ] || fail "missing templates/$doc.md.example"
    sed "s|<repo>|$name|g" "$root/templates/$doc.md.example" > "$doc.md"
    git add -- "$doc.md" || fail "git add failed for $doc.md (is it ignored by the repo's .gitignore?)"
    added="$added $doc.md"
    echo "created $doc.md from the template"
  fi
done

git_dir=$(git rev-parse --git-common-dir)
mkdir -p "$git_dir/info"
exclude="$git_dir/info/exclude"
if ! grep -qxF '.claude/worktrees/' "$exclude" 2>/dev/null; then
  echo '.claude/worktrees/' >> "$exclude"
fi

if [ -n "$added" ]; then
  if [ -e ARCHITECTURE.md ] && [ -e BRIEFING.md ] && [ "$added" = " BRIEFING.md ARCHITECTURE.md" ]; then
    git commit -q -m "Add agent briefing and architecture documents" -- BRIEFING.md ARCHITECTURE.md \
      || fail "git commit failed. Check git user.name and user.email, and any commit hooks in the repo"
  elif [ "$added" = " BRIEFING.md" ]; then
    git commit -q -m "Add agent briefing document" -- BRIEFING.md \
      || fail "git commit failed. Check git user.name and user.email, and any commit hooks in the repo"
  else
    git commit -q -m "Add agent architecture document" -- ARCHITECTURE.md \
      || fail "git commit failed. Check git user.name and user.email, and any commit hooks in the repo"
  fi
  echo "committed locally:$added"
fi

branch=$(git symbolic-ref --short -q HEAD || echo "detached HEAD")
echo "repos/$name is ready on $branch"
