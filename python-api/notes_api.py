"""The practice service for the pyapi video: a tiny web API on localhost port 8000 (standard library only).
  GET  /health          200 {"status": "ok"}
  GET  /servers         200 {"servers": ["web1", "web2"]}
  GET  /servers/<name>  200 for web1/web2, 404 for anything else
  GET  /slow            answers after 60 seconds
  GET  /flaky           503 the first 2 times, then 200
  POST /notes           201, echoes the JSON it was sent with an id
  POST /alerts          200 "ok", like a Slack incoming webhook; appends the "text" to /tmp/alerts.txt
"""
import json
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

SERVERS = ["web1", "web2"]
calls = {"flaky": 0}


class Handler(BaseHTTPRequestHandler):
    def send(self, code, body):
        data = (json.dumps(body) + "\n").encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        p = self.path.rstrip("/")
        if p == "/health":
            self.send(200, {"status": "ok"})
        elif p == "/servers":
            self.send(200, {"servers": SERVERS})
        elif p.startswith("/servers/"):
            name = p.split("/")[2]
            if name in SERVERS:
                self.send(200, {"name": name, "status": "up"})
            else:
                self.send(404, {"error": f"no server called {name}"})
        elif p == "/slow":
            time.sleep(60)
            self.send(200, {"status": "finally"})
        elif p == "/flaky":
            calls["flaky"] += 1
            if calls["flaky"] <= 2:
                self.send(503, {"error": "busy, try again"})
            else:
                self.send(200, {"status": "ok"})
        else:
            self.send(404, {"error": "not found"})

    def do_POST(self):
        size = int(self.headers.get("Content-Length", 0))
        body = json.loads(self.rfile.read(size) or b"{}")
        p = self.path.rstrip("/")
        if p == "/notes":
            self.send(201, {"id": 1, **body})
        elif p == "/alerts":
            with open("/tmp/alerts.txt", "a") as f:
                f.write(body.get("text", "") + "\n")
            self.send(200, "ok")
        else:
            self.send(404, {"error": "not found"})

    def log_message(self, *args):
        pass


ThreadingHTTPServer(("localhost", 8000), Handler).serve_forever()
