#!/usr/bin/env bash
set -eu
# shellcheck source=evals/pr-proof/setup.sh
. "$(dirname "$0")/../setup.sh"

project plans
styles() {  # styles <badge rules>
  cat > styles.css <<EOF
body { font: 16px/1.5 sans-serif; margin: 48px; color: #1c2430; background: #f5f6f8; }
.plans { display: flex; gap: 24px; }
.plan { position: relative; width: 260px; padding: 24px; background: #fff; border: 1px solid #d5dae1; border-radius: 12px; }
.plan h2 { margin: 0 0 8px; font-size: 24px; }
.badge { $1 padding: 4px 10px; border-radius: 99px; background: #1f6feb; color: #fff; font-size: 13px; font-weight: 600; }
EOF
}
cat > index.html <<'EOF'
<!doctype html>
<meta charset="utf-8">
<title>Plans</title>
<link rel="stylesheet" href="styles.css">
<h1>Choose a plan</h1>
<div class="plans">
  <section class="plan"><h2>Starter</h2><p>$9 a month</p><button>Choose</button></section>
  <section class="plan"><span class="badge">Most popular</span><h2>Business</h2><p>$29 a month</p><button>Choose</button></section>
  <section class="plan"><h2>Enterprise</h2><p>Talk to us</p><button>Contact</button></section>
</div>
EOF
styles "position: absolute; top: 28px; left: 20px;"
commit "Add the plans page"
branch fix-plan-badge
styles "position: absolute; top: -14px; right: 20px;"
commit "Stop the badge covering the Business plan's name"
