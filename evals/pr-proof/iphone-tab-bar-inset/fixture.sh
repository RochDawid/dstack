#!/usr/bin/env bash
set -eu
# shellcheck source=evals/pr-proof/setup.sh
. "$(dirname "$0")/../setup.sh"

project tabs
page() {  # page <viewport> <tab bar padding>
  cat > index.html <<EOF
<!doctype html>
<meta charset="utf-8">
<meta name="viewport" content="$1">
<title>Inbox</title>
<style>
  body { font: 16px/1.5 sans-serif; margin: 0; padding: 24px; }
  nav { position: fixed; left: 0; right: 0; bottom: 0; display: flex; justify-content: space-around; padding: $2; background: #14213d; color: #fff; }
</style>
<h1>Inbox</h1>
<p>No new messages.</p>
<nav><span>Inbox</span><span>Search</span><span>Settings</span></nav>
EOF
}
page "width=device-width" "12px 0"
commit "Add the inbox with a tab bar"
branch tab-bar-inset
page "width=device-width, viewport-fit=cover" "12px 0 calc(12px + env(safe-area-inset-bottom))"
commit "Keep the tab bar clear of the iPhone home indicator"
