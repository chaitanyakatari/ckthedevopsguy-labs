import os
import re
import signal
import sys
import psycopg
from http.server import BaseHTTPRequestHandler, HTTPServer

DB = os.environ["DATABASE_URL"]
HOST = re.sub(r".*@([^:/]+).*", r"\1", DB)


def clean(e):   # name the database host as written in DATABASE_URL, not its container IP address
    return re.sub(r'at "[0-9a-f.:]+"', f'at "{HOST}"', f"error: {e}".strip())


def db():
    c = psycopg.connect(DB, autocommit=True)
    c.execute("CREATE TABLE IF NOT EXISTS notes (id serial PRIMARY KEY, text text NOT NULL)")
    return c


class App(BaseHTTPRequestHandler):
    def reply(self, code, text):
        body = (text + "\n").encode()
        self.send_response(code)
        self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        try:
            with db() as c:
                rows = c.execute("SELECT id, text FROM notes ORDER BY id").fetchall()
        except Exception as e:
            return self.reply(500, clean(e))
        self.reply(200, "\n".join([f"notes: {len(rows)}"] + [f"{i}. {t}" for i, t in rows]))

    def do_POST(self):
        text = self.rfile.read(int(self.headers.get("Content-Length", 0))).decode().strip()
        try:
            with db() as c:
                c.execute("INSERT INTO notes (text) VALUES (%s)", (text,))
        except Exception as e:
            return self.reply(500, clean(e))
        self.reply(201, f"saved: {text}")

    def log_message(self, fmt, *args):
        print(f"app: {self.command} {self.path} {args[1]}", flush=True)


signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))   # stop at once on docker stop
print("app: connecting to the database", flush=True)   # like most real apps: connect once at start, give up if it fails
try:
    db().close()
except Exception as e:
    print(f"app: {clean(e)}", flush=True)
    sys.exit(1)
print("app: connected", flush=True)
print("app: listening on port 8000", flush=True)
HTTPServer(("", 8000), App).serve_forever()
