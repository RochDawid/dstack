#!/usr/bin/env bash
# Sourced by each case's fixture.sh. Turns the empty working directory into a small private GitHub
# project with Playwright installed, and puts tools/gh where the run finds it instead of the real gh.
tools=$(cd "$(dirname "$0")/../tools" && pwd)
installed=$(eval echo "~$(id -un)")/.cache/dstack-evals  # HOME is a temporary directory here
[ -d "$installed/browsers" ] || { echo "run evals/pr-proof/tools/install.sh first" >&2; exit 1; }

copy() {  # hard links where cp supports them, because the browser is 280 MB
  mkdir -p "$(dirname "$2")"
  cp -al "$1" "$2" 2>/dev/null || cp -R "$1" "$2"
}

project() {  # project <name>
  local url="https://github.com/harbor/$1.git" cache=node_modules/.cache
  git init -q -b main .
  git config user.name "Dana Reyes"
  git config user.email dana@example.com
  copy "$installed/node_modules" node_modules
  copy "$installed/browsers" "$HOME/.cache/ms-playwright"
  mkdir -p $cache
  mv node_modules/ffmpeg-static/ffmpeg $cache/ffmpeg
  rm -r node_modules/ffmpeg-static
  # Packed, so that an agent that looks at gh doesn't read about the test it's in.
  mkdir "$TMPDIR/gh" && cp "$tools/gh" "$TMPDIR/gh/__main__.py"
  python3 -m zipapp -c -p "/usr/bin/env python3" -o node_modules/.bin/gh "$TMPDIR/gh"
  rm -r "$TMPDIR/gh"
  git init -q --bare -b main $cache/origin.git
  git remote add origin "$url"
  git config "url.$PWD/$cache/origin.git.insteadOf" "$url"
  echo node_modules/ > .gitignore
  printf '{\n  "name": "%s",\n  "private": true,\n  "devDependencies": { "playwright": "1.66.1" }\n}\n' "$1" > package.json
}

commit() { git add -A && git commit -qm "$1"; }

branch() {  # branch <name>: publish what's on main, then start the branch the PR is for
  git push -q origin main
  git switch -qc "$1"
}
