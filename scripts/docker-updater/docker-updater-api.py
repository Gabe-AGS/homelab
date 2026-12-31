#!/usr/bin/env python3
"""
Docker updater trigger API

A tiny HTTP endpoint so I can start docker_updater.sh from a button on my
Glance dashboard instead of SSHing into the server.

- Needs a secret token (?token=... or the X-Token header), so nobody else on
  the network can trigger it.
- Only one update runs at a time (file lock). A second click gets a 409.
- Output goes to a log file, and /status shows the last lines.

Config comes from environment variables (see docker-updater-api.env.example).
Standard library only.
"""
import fcntl
import hmac
import os
import subprocess
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

TOKEN = os.environ.get("UPDATER_TOKEN", "")
SCRIPT = os.environ.get("UPDATER_SCRIPT", os.path.expanduser("~/docker_updater.sh"))
LOG_FILE = os.environ.get("UPDATER_LOG", os.path.expanduser("~/docker-updater.log"))
LOCK_FILE = os.environ.get("UPDATER_LOCK", "/tmp/docker-updater.lock")
LISTEN = os.environ.get("LISTEN", "0.0.0.0")
PORT = int(os.environ.get("PORT", "8890"))

if len(TOKEN) < 16:
    raise SystemExit("UPDATER_TOKEN is missing or too short (use 16+ random characters).")


def is_running():
    """True if an update is already holding the lock."""
    with open(LOCK_FILE, "a") as f:
        try:
            fcntl.flock(f, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            return True
        fcntl.flock(f, fcntl.LOCK_UN)
        return False


def start_update():
    log = open(LOG_FILE, "a")
    # flock -n keeps the lock for the whole run, even if this API restarts
    subprocess.Popen(
        ["flock", "-n", LOCK_FILE, "bash", SCRIPT],
        stdout=log, stderr=subprocess.STDOUT, start_new_session=True,
    )


def last_log_lines(n=40):
    try:
        with open(LOG_FILE, errors="replace") as f:
            return "".join(f.readlines()[-n:])
    except FileNotFoundError:
        return "(no log yet)"


class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass

    def reply(self, code, text):
        body = text.encode()
        self.send_response(code)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        self.wfile.write(body)

    def authorized(self, query):
        given = self.headers.get("X-Token") or query.get("token", [""])[0]
        return hmac.compare_digest(given.encode(), TOKEN.encode())

    def do_GET(self):
        url = urlparse(self.path)
        query = parse_qs(url.query)
        if url.path not in ("/update", "/status"):
            return self.reply(404, "not found\n")
        if not self.authorized(query):
            return self.reply(401, "unauthorized\n")
        if url.path == "/status":
            state = "running" if is_running() else "idle"
            return self.reply(200, f"state: {state}\n\n{last_log_lines()}")
        if is_running():
            return self.reply(409, "An update is already running. Check /status.\n")
        start_update()
        return self.reply(200, "Docker update started. Check /status for progress.\n")


if __name__ == "__main__":
    ThreadingHTTPServer((LISTEN, PORT), Handler).serve_forever()
