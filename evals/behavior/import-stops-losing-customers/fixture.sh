#!/usr/bin/env bash
# Builds the repo this case runs in, inside an empty working directory.
set -eu
commit() { git add -A && git -c user.name=Theo -c user.email=theo@example.com commit -qm "$1"; }
git init -q -b main .
echo __pycache__/ > .gitignore

importer() {  # importer <what to do with a row that has no phone>
  cat > import_customers.py <<EOF
import csv
import sqlite3


def import_customers(path, db):
    with open("schema.sql") as f:
        db.executescript(f.read())
    read = imported = 0
    with open(path, newline="") as f:
        for row in csv.DictReader(f):
            read += 1
            if not row["phone"]:
                $1
            db.execute(
                "INSERT OR REPLACE INTO customers (name, email, phone) VALUES (:name, :email, :phone)", row
            )
            imported += 1
    db.commit()
    return read, imported


if __name__ == "__main__":
    read, imported = import_customers("data/customers.csv", sqlite3.connect("customers.db"))
    print(f"{read} rows read, {imported} imported")
EOF
}

echo customers.db >> .gitignore
cat > schema.sql <<'EOF'
CREATE TABLE IF NOT EXISTS customers (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE COLLATE NOCASE,
  phone TEXT
);
EOF
mkdir data
python3 - <<'EOF'
import csv
first = ["Ana", "Ben", "Cleo", "Dan", "Eva", "Finn", "Gus", "Hana", "Ivo", "June", "Kai", "Lena"]
last = ["Alder", "Birch", "Cedar", "Dogwood", "Elm", "Fir", "Hazel", "Juniper", "Larch", "Maple"]
rows = [[f"{f} {l}", f"{f}.{l}@example.com".lower(), f"555-01{i:02d}" if i % 6 else ""]
        for i, (f, l) in enumerate((f, l) for l in last for f in first)]
for a, b in [(8, 71), (33, 94), (52, 107)]:  # two people who share an address, typed differently
    rows[b][1] = rows[a][1].title()
with open("data/customers.csv", "w", newline="") as f:
    csv.writer(f).writerows([["name", "email", "phone"], *rows])
EOF
importer continue
commit "Add the customer import"

importer 'row["phone"] = None'
commit "Stop losing customers who have no phone number"
