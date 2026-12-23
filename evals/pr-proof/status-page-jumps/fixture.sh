#!/usr/bin/env bash
set -eu
# shellcheck source=evals/pr-proof/setup.sh
. "$(dirname "$0")/../setup.sh"

project status
page() {  # page <notice rules>
  cat > index.html <<EOF
<!doctype html>
<meta charset="utf-8">
<title>Status</title>
<style>
  body { font: 16px/1.5 sans-serif; margin: 40px auto; width: 520px; color: #1c2430; }
  #notice { padding: 12px 16px; background: #fff3cd; border-radius: 8px; $1 }
  li { padding: 10px 0; border-bottom: 1px solid #d5dae1; }
</style>
<h1>Harbor status</h1>
<div id="notice"></div>
<ul><li>API: operational</li><li>Dashboard: operational</li><li>Webhooks: operational</li><li>Email: operational</li></ul>
<script src="notices.js"></script>
EOF
}
cat > notices.js <<'EOF'
const notices = [
  'All systems are operational.',
  'Scheduled maintenance on Sunday from 02:00 to 04:00 UTC. Webhooks may be delayed while we move them to new servers, and will be retried automatically. No action is needed.',
]
let shown = 0
const show = () => { document.getElementById('notice').textContent = notices[shown++ % notices.length] }
show()
setInterval(show, 4000)
EOF
page ""
commit "Add the status page"
git push -q origin main
