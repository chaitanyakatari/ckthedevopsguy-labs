"""notes-api: the practice API for "curl and HTTP, zero to hero" (CK The DevOps Guy).

Python standard library only. Run it in a container:
  docker run -d --name notes -p 8080:8080 -v "$PWD:/app" python:3.13-alpine python /app/server.py
The notes live in memory, so they reset every time the container restarts.

  GET    /               hello
  GET    /notes          all notes
  GET    /notes/<id>     one note (404 if there is none)
  POST   /notes          add a note: JSON {"text": "..."} with Content-Type: application/json
  DELETE /notes/<id>     needs the header  Authorization: Bearer letmein-123  (a practice token)
  GET    /old-notes      moved: 301 to /notes
  GET    /crash          a server error (500)
  GET    /admin          needs basic auth: user admin, password practice (curl -u admin:practice)

HTTPS (curl errors video): make a self-signed certificate, then start a second container with it:
  openssl req -x509 -newkey rsa:2048 -nodes -days 365 -subj "/CN=localhost" \
    -addext "subjectAltName=DNS:localhost" -keyout key.pem -out cert.pem
  docker run -d --name notes-tls -p 8443:8443 -v "$PWD:/app" -e PORT=8443 \
    -e TLS_CERT=/app/cert.pem -e TLS_KEY=/app/key.pem python:3.13-alpine python /app/server.py
"""
import base64
import json
import os
import re
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

TOKEN = os.environ.get("NOTES_TOKEN", "letmein-123")   # practice value, not a secret
READ_ONLY = "reader-456"                                 # a real token that may only read: 403 on DELETE
ADMIN = ("admin", "practice")                            # basic auth for GET /admin, practice values
NOTES = [
    {"id": 1, "text": "buy milk", "done": False},
    {"id": 2, "text": "learn curl", "done": False},
    {"id": 3, "text": "call mum", "done": True},
]


class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    server_version = "notes-api/1.0"
    def version_string(self):
        return self.server_version

    def log_message(self, fmt, *args):   # "GET /notes 200": no client address in the logs
        print(f"{self.command} {self.path} {args[1] if len(args) > 1 else ''}", flush=True)

    def send(self, code, body, headers=None):
        data = (json.dumps(body) + "\n").encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        for k, v in (headers or {}).items():
            self.send_header(k, v)
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(data)

    def note_id(self):
        m = re.fullmatch(r"/notes/([^/]+)", self.path)
        if not m:
            return None
        if not m.group(1).isdigit():
            self.send(400, {"error": "note id must be a number"})
            return False
        n = int(m.group(1))
        for note in NOTES:
            if note["id"] == n:
                return note
        self.send(404, {"error": f"note {n} not found"})
        return False

    def not_allowed(self, allow):
        self.send(405, {"error": f"{self.command} is not allowed here"}, {"Allow": allow})

    def do_GET(self):
        p = self.path
        if p == "/":
            return self.send(200, {"message": "Hello! This is the notes API.", "try": "/notes"})
        if p == "/notes":
            return self.send(200, NOTES)
        if p == "/old-notes":
            return self.send(301, {"moved": "/notes"}, {"Location": "/notes"})
        if p == "/crash":
            return self.send(500, {"error": "something broke on the server"})
        if p == "/admin":
            auth = self.headers.get("Authorization", "")
            if not auth.startswith("Basic "):
                return self.send(401, {"error": "log in first"}, {"WWW-Authenticate": 'Basic realm="notes"'})
            try:
                user, _, pw = base64.b64decode(auth[6:]).decode().partition(":")
            except Exception:
                user, pw = "", ""
            if (user, pw) != ADMIN:
                return self.send(401, {"error": "wrong user or password"}, {"WWW-Authenticate": 'Basic realm="notes"'})
            return self.send(200, {"message": f"Hello, {user}. You are logged in.", "notes": len(NOTES)})
        note = self.note_id()
        if note:
            return self.send(200, note)
        if note is None:
            self.send(404, {"error": f"no such path: {p}"})

    do_HEAD = do_GET

    def do_POST(self):
        if self.path != "/notes":
            return self.not_allowed("GET, DELETE") if self.path.startswith("/notes/") else self.send(404, {"error": f"no such path: {self.path}"})
        raw = self.rfile.read(int(self.headers.get("Content-Length") or 0))
        if self.headers.get("Content-Type", "").split(";")[0].strip() != "application/json":
            return self.send(415, {"error": "Content-Type must be application/json"})
        try:
            body = json.loads(raw)
        except ValueError:
            return self.send(400, {"error": "body is not valid JSON"})
        if not isinstance(body, dict) or not str(body.get("text", "")).strip():
            return self.send(400, {"error": "text is required"})
        note = {"id": max([n["id"] for n in NOTES] + [0]) + 1, "text": str(body["text"]), "done": bool(body.get("done", False))}
        NOTES.append(note)
        self.send(201, note, {"Location": f"/notes/{note['id']}"})

    def do_DELETE(self):
        if self.path == "/notes":
            return self.not_allowed("GET, POST")
        auth = self.headers.get("Authorization")
        if not auth:
            return self.send(401, {"error": "missing token"}, {"WWW-Authenticate": "Bearer"})
        if auth not in (f"Bearer {TOKEN}", f"Bearer {READ_ONLY}"):
            return self.send(401, {"error": "invalid token"}, {"WWW-Authenticate": "Bearer"})
        if auth == f"Bearer {READ_ONLY}":
            return self.send(403, {"error": "this token can only read"})
        note = self.note_id()
        if note:
            NOTES.remove(note)
            self.send(200, {"deleted": note["id"]})
        elif note is None:
            self.send(404, {"error": f"no such path: {self.path}"})

    def do_PUT(self):
        if self.path == "/notes":
            return self.not_allowed("GET, POST")
        if self.path.startswith("/notes/"):
            return self.not_allowed("GET, DELETE")
        self.send(404, {"error": f"no such path: {self.path}"})

    do_PATCH = do_PUT


if __name__ == "__main__":
    port = int(os.environ.get("PORT", "8080"))
    server = ThreadingHTTPServer(("0.0.0.0", port), Handler)
    cert = os.environ.get("TLS_CERT")          # set TLS_CERT (and TLS_KEY) to serve HTTPS instead
    if cert:
        import ssl
        ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
        ctx.load_cert_chain(cert, os.environ.get("TLS_KEY"))
        server.socket = ctx.wrap_socket(server.socket, server_side=True)
    print(f"notes-api listening on port {port}" + (" (HTTPS)" if cert else ""), flush=True)
    server.serve_forever()
