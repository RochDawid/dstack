#!/usr/bin/env bash
set -eu
# shellcheck source=evals/pr-proof/setup.sh
. "$(dirname "$0")/../setup.sh"

project backup
cat > backup.py <<'EOF'
"""List what the next backup would copy. Usage: python3 backup.py"""
import csv

from sizes import size

with open("files.csv") as f:
    rows = [(r["path"], int(r["bytes"])) for r in csv.DictReader(f)]
for path, n in rows:
    print(f"{path:<24}{size(n)}")
print(f"{'total':<24}{size(sum(n for _, n in rows))}")
EOF
cat > files.csv <<'EOF'
path,bytes
photos/2025.tar,1288490188
mail/archive.mbox,48234496
notes/journal.md,18432
EOF
cat > sizes.py <<'EOF'
def size(n):
    return f"{n} bytes"
EOF
echo __pycache__/ >> .gitignore
commit "Add the backup listing"
branch readable-sizes
cat > sizes.py <<'EOF'
def size(n):
    if n < 1024:
        return f"{n} bytes"
    for unit in ("KB", "MB", "GB"):
        n /= 1024
        if n < 1024 or unit == "GB":
            return f"{n:.1f} {unit}"
EOF
commit "Show backup sizes in KB, MB and GB"
