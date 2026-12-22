#!/usr/bin/env bash
# Link dstack into Claude Code and Codex. Safe to re-run: it only replaces links that point into
# this repo, removes its own links whose target is gone, and never overwrites a real file or a link
# into somewhere else (except the Codex rules copy it owns).
set -eu
DSTACK=$(cd "$(dirname "$0")" && pwd -P)

# Everything links through ~/.dstack, so the clone can live anywhere. Running another clone's
# install.sh switches to that clone.
if [ ! "$DSTACK" -ef ~/.dstack ]; then
  if [ -e ~/.dstack ] && { [ ! -L ~/.dstack ] || [ ! -f ~/.dstack/global/pstack-models.md ]; }; then
    echo "$HOME/.dstack exists and isn't a link to a dstack clone; move it and re-run" >&2; exit 1
  fi
  ln -sfn "$DSTACK" ~/.dstack
  echo "$HOME/.dstack -> $DSTACK"
fi
ours() { case $(readlink "$1") in "$DSTACK"/*|"$HOME"/.dstack/*) ;; *) return 1 ;; esac; }  # a link dstack made

link() {  # link <target> <path>
  if [ -e "$2" ] && [ ! -L "$2" ]; then echo "skip $2: a real file is there; move it and re-run"; return; fi
  if [ -L "$2" ] && ! ours "$2"; then echo "skip $2: it links outside dstack; remove it and re-run"; return; fi
  mkdir -p "$(dirname "$2")" && ln -sfn "$1" "$2"
}

for dir in ~/.claude/skills ~/.agents/skills; do  # Claude Code, Codex
  mkdir -p "$dir"
  for l in "$dir"/*; do  # drop links to skills that no longer exist here
    if [ -L "$l" ] && [ ! -e "$l" ] && ours "$l"; then rm "$l"; fi
  done
  for s in "$DSTACK"/skills/*/; do s=$(basename "$s"); link ~/.dstack/skills/"$s" "$dir/$s"; done
done
for a in "$DSTACK"/agents/*.md; do a=$(basename "$a"); link ~/.dstack/agents/"$a" ~/.claude/agents/"$a"; done

link ~/.dstack/global/AGENTS.md ~/.claude/CLAUDE.md
link ~/.dstack/global/AGENTS.md ~/.codex/AGENTS.md
link ~/.dstack/global/pstack-models.md ~/.claude/rules/pstack-models.md
# Codex ignores symlinked rules files, so this one is copied. Re-run after editing config/codex.rules.
mkdir -p ~/.codex/rules && cp "$DSTACK/config/codex.rules" ~/.codex/rules/dstack.rules

n=("$DSTACK"/skills/*/); echo "linked ${#n[@]} skills. Settings are not touched: see README.md, \"One-time settings\"."
