#!/usr/bin/env bash
# Installs the browser and ffmpeg the pr-proof cases need. They go outside the repo because each run
# hard-links them, and `claude plugin eval` refuses hard links under evals/.
set -eu
dir=~/.cache/dstack-evals
mkdir -p $dir/runs
cp "$(dirname "$0")/package.json" $dir/
cd $dir
bun install --no-save
PLAYWRIGHT_BROWSERS_PATH=$dir/browsers node_modules/.bin/playwright install chromium-headless-shell
