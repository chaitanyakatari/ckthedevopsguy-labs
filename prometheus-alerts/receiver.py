# A tiny webhook receiver: prints every notification Alertmanager sends.
import json
from http.server import BaseHTTPRequestHandler, HTTPServer


class Handler(BaseHTTPRequestHandler):
    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        for a in body["alerts"]:
            print(a["status"].upper(), a["labels"]["alertname"], "-", a["annotations"].get("summary", ""))
        self.send_response(200)
        self.end_headers()

    def log_message(self, *args):
        pass


print("waiting for alerts on port 8080")
HTTPServer(("", 8080), Handler).serve_forever()
