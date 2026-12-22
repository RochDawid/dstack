#!/usr/bin/env bash
set -eu
# shellcheck source=evals/pr-proof/setup.sh
. "$(dirname "$0")/../setup.sh"

project checkout
cat > index.html <<'EOF'
<!doctype html>
<meta charset="utf-8">
<title>Checkout</title>
<form><label>Card number <input id="card"></label> <button>Pay</button><p id="error" role="alert"></p></form>
<script type="module" src="form.js"></script>
EOF
cat > form.js <<'EOF'
import { messages } from './messages.js'

document.querySelector('form').onsubmit = (event) => {
  event.preventDefault()
  const digits = document.getElementById('card').value.replace(/\s/g, '')
  document.getElementById('error').textContent = digits.length === 16 ? '' : messages.cardNumber
}
EOF
cat > messages.js <<'EOF'
export const messages = {
  cardNumber: 'Invalid input.',
  cardExpired: 'Error: card expired.',
  cardDeclined: 'Transaction failed (code 05).',
}
EOF
commit "Add the checkout form"
branch clearer-card-errors
cat > messages.js <<'EOF'
export const messages = {
  cardNumber: 'Enter the 16 digits on the front of your card.',
  cardExpired: 'This card has expired. Try another card.',
  cardDeclined: 'Your bank declined this card. Try another card or contact your bank.',
}
EOF
commit "Say what to do in card error messages"
