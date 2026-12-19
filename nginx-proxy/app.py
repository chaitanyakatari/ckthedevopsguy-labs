"""A tiny app for the Nginx reverse proxy video: it answers with what it received.
Settings (environment): NAME (shown in every answer), PAGES (the paths it has, default "/,/notes"), PORT (default 3000).
Any other path gets a 404 from the app itself.
"""
import json, os, socket
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

NAME = os.environ.get("NAME", "app")
PORT = int(os.environ.get("PORT", "3000"))
PAGES = os.environ.get("PAGES", "/,/notes").split(",")


class App(BaseHTTPRequestHandler):
    def do_GET(self):
        code = 200 if self.path in PAGES else 404
        body = {"error": f"{NAME} has no page {self.path}"} if code == 404 else {"app": NAME, "served_by": socket.gethostname(), "path": self.path,
                "host": self.headers.get("Host"), "client": self.client_address[0],
                "x_forwarded_for": self.headers.get("X-Forwarded-For")}
        data = (json.dumps(body, indent=2) + "\n").encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def log_message(self, fmt, *args):
        print(f"{NAME}: {self.command} {self.path}", flush=True)


print(f"{NAME} listening on port {PORT}", flush=True)
ThreadingHTTPServer(("0.0.0.0", PORT), App).serve_forever()
