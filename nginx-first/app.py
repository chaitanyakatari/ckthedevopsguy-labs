"""A tiny app for the Nginx videos: Nginx sits in front of it.
Run it in Docker (see the description):  docker run -d --name app --network web -v "$PWD:/app" python:3.13-alpine python /app/app.py
Pages:  /       a hello message (JSON)
        /slow   waits 10 seconds before it answers (for timeouts)
        /crash  the app crashes while answering: no answer at all
Settings (environment): PORT (default 3000), HOST (default 0.0.0.0: every address. 127.0.0.1 = only inside its own container).
"""
import json, os, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

HOST = os.environ.get("HOST", "0.0.0.0")
PORT = int(os.environ.get("PORT", "3000"))


class App(BaseHTTPRequestHandler):
    def send_json(self, code, body):
        data = (json.dumps(body) + "\n").encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        if self.path == "/crash":
            notes = {}
            print(notes["missing"])   # a bug: KeyError, so the app never answers
        if self.path == "/slow":
            time.sleep(10)
        self.send_json(200, {"message": "Hello from the app", "path": self.path})

    def log_message(self, fmt, *args):
        print(f"app: {self.command} {self.path}", flush=True)


print(f"app listening on {HOST}:{PORT}", flush=True)
ThreadingHTTPServer((HOST, PORT), App).serve_forever()
