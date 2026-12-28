"""The ship's status board: a tiny web app. Needs Python 3 and nothing else.

    python3 app.py            then open http://localhost:8000
    PORT=9000 python3 app.py  if port 8000 is taken
"""

import json
import os
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

import board


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/":
            self.reply(200, "text/html", board.render_page(board.load_crew()))
        elif self.path == "/health":
            self.reply(200, "application/json", json.dumps({"status": "ok"}))
        else:
            self.reply(404, "text/plain", "Not found\n")

    def reply(self, code, kind, body):
        data = body.encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", f"{kind}; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)


def main():
    host = os.environ.get("HOST", "127.0.0.1")
    port = int(os.environ.get("PORT", "8000"))
    server = ThreadingHTTPServer((host, port), Handler)
    print(f"Status board on http://{host}:{port}  (Ctrl+C to stop)", flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nBoard switched off.")


if __name__ == "__main__":
    main()
