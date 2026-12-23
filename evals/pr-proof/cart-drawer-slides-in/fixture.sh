#!/usr/bin/env bash
set -eu
# shellcheck source=evals/pr-proof/setup.sh
. "$(dirname "$0")/../setup.sh"

project shop
cat > index.html <<'EOF'
<!doctype html>
<meta charset="utf-8">
<title>Shop</title>
<link rel="stylesheet" href="styles.css">
<header><h1>Harbor Shop</h1><button id="cart">Cart (2)</button></header>
<p>Free delivery on orders over $40.</p>
<aside id="drawer"><h2>Your cart</h2><ul><li>Canvas tote, $18</li><li>Enamel mug, $12</li></ul><button id="close">Close</button></aside>
<script src="app.js"></script>
EOF
cat > app.js <<'EOF'
const drawer = document.getElementById('drawer')
document.getElementById('cart').onclick = () => drawer.classList.add('open')
document.getElementById('close').onclick = () => drawer.classList.remove('open')
EOF
styles() {  # styles <closed rules> <open rules>
  cat > styles.css <<EOF
body { font: 16px/1.5 sans-serif; margin: 40px; color: #1c2430; }
header { display: flex; justify-content: space-between; align-items: center; }
aside { position: fixed; top: 0; right: 0; bottom: 0; width: 340px; padding: 24px; background: #14213d; color: #fff; $1 }
aside.open { $2 }
EOF
}
styles "display: none;" "display: block;"
commit "Add the shop page with a cart drawer"
git push -q origin main
