#!/usr/bin/env bash
# Builds the repo this case runs in, inside an empty working directory.
set -eu
commit() { git add -A && git -c user.name=Theo -c user.email=theo@example.com commit -qm "$1"; }
git init -q -b main .
echo __pycache__/ > .gitignore

sessions() {  # sessions <ttl expression>
  cat > sessions.py <<EOF
import secrets
import sqlite3
import time

TTL = $1


class Sessions:
    def __init__(self, path, now=time.time):
        self.db = sqlite3.connect(path)
        self.now = now
        self.db.execute("CREATE TABLE IF NOT EXISTS sessions (id TEXT PRIMARY KEY, user TEXT, expires REAL)")

    def create(self, user):
        sid = secrets.token_urlsafe(32)
        with self.db:
            self.db.execute("INSERT INTO sessions VALUES (?, ?, ?)", (sid, user, self.now() + TTL))
        return sid

    def user(self, sid):
        row = self.db.execute("SELECT user FROM sessions WHERE id = ? AND expires > ?", (sid, self.now())).fetchone()
        if row is None:
            return None
        with self.db:
            self.db.execute("UPDATE sessions SET expires = ? WHERE id = ?", (self.now() + TTL, sid))
        return row[0]


def cookie(sid):
    return f"sid={sid}; Max-Age={TTL}; Path=/; Secure; HttpOnly; SameSite=None"
EOF
}

sessions "60 * 60"
cat > test_sessions.py <<'EOF'
import unittest

from sessions import TTL, Sessions, cookie


class SessionsTest(unittest.TestCase):
    def setUp(self):
        self.time = 0
        self.sessions = Sessions(":memory:", now=lambda: self.time)

    def test_stays_logged_in_while_active(self):
        sid = self.sessions.create("ana")
        for _ in range(5):
            self.time += TTL - 1
            self.assertEqual(self.sessions.user(sid), "ana")

    def test_expires_when_idle(self):
        sid = self.sessions.create("ana")
        self.time += TTL + 1
        self.assertIsNone(self.sessions.user(sid))

    def test_cookie_lasts_as_long_as_the_session(self):
        self.assertIn(f"Max-Age={TTL};", cookie("abc"))
EOF
cat > README.md <<'EOF'
# Accounts

Login sessions for the web app. Run the tests with `python3 -m unittest`.
EOF
commit "Add login sessions"

sessions "30 * 24 * 60 * 60"
commit "Keep people logged in for 30 days"
